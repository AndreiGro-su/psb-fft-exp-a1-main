unit Unit17;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, VclTee.TeeGDIPlus, Vcl.StdCtrls,
  VCLTee.Series, VCLTee.TeEngine, Vcl.ExtCtrls, VCLTee.TeeProcs, VCLTee.Chart,
  Vcl.ComCtrls, System.Math;

type
  TForm17 = class(TForm)
    LogBox: TListBox;
    Label1: TLabel;
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    GroupBox1: TGroupBox;
    Chart2: TChart;
    Sample512: TButton;
    Sample1024: TButton;
    Sample2048: TButton;
    GroupBox2: TGroupBox;
    Label2: TLabel;
    Label3: TLabel;
    RadioButton1: TRadioButton;
    RadioButton2: TRadioButton;
    ClearButton: TButton;
    OpenDialog1: TOpenDialog;
    OpenDialog2: TOpenDialog;
    AnalyzeButton: TButton;
    Chart3: TChart;
    Chart4: TChart;
    LineSeries2: TLineSeries;
    BarSeries1: TBarSeries;
    LineSeries1: TBarSeries;
    HanningFR: TLineSeries;
    WindowFR: TLineSeries;
    ECGTimeDomain: TLineSeries;
    ECGHanningFD: TBarSeries;
    ECGRectangularFD: TBarSeries;
    PlotWaveECGFreqDomain: TBarSeries;
    PlotFullECGFreqDomain: TBarSeries;
    GroupBox3: TGroupBox;
    LoadECG: TButton;
    Chart1: TChart;
    Chart5: TChart;
    Chart7: TChart;
    GroupBox4: TGroupBox;
    Chart10: TChart;
    Chart9: TChart;
    Chart6: TChart;
    Chart8: TChart;
    GenerateWindow: TButton;
    ApplyWindow: TButton;
    Label4: TLabel;
    Label5: TLabel;
    Chart11: TChart;
    HanningTD: TLineSeries;
    RectTD: TLineSeries;
    Chart12: TChart;
    SegmentedQRSHanning: TLineSeries;
    Chart13: TChart;
    SegmentedQRSRect: TLineSeries;
    SegmentedTRect: TLineSeries;
    SegmentedPRect: TLineSeries;
    SegmentedPHanning: TLineSeries;
    SegmentedTHanning: TLineSeries;
    procedure Sample2048Click(Sender: TObject);
    procedure Sample1024Click(Sender: TObject);
    procedure Sample512Click(Sender: TObject);
    procedure AnalyzeButtonClick(Sender: TObject);
    procedure ClearButtonClick(Sender: TObject);
    procedure LoadECGClick(Sender: TObject);
    procedure GenerateWindowClick(Sender: TObject);
    procedure ApplyWindowClick(Sender: TObject);

  private
    SAMPLING_RATE: Double;
    time_data: TArray<Double>;
    signal_data: TArray<Double>;
    freq_axis_dft: TArray<Double>;
    mag_dft: TArray<Double>;
    freq_axis_fft: TArray<Double>;
    mag_fft: TArray<Double>;
    ECG_SAMPLING_RATE: Double;
    ECG_WAVE_LENGTH_APPROX: Integer;
    ecg_time: TArray<Double>;
    ecg_ml2_raw: TArray<Double>;
    hanning_window: TArray<Double>;
    rectangular_window: TArray<Double>;
    rect_win_freq: TArray<Double>;
    rect_win_mag: TArray<Double>;
    ecg_ml2_hanning: TArray<Double>;
    ecg_ml2_rectangular: TArray<Double>;
    ecg_wave_freq: TArray<Double>;
    ecg_wave_mag: TArray<Double>;
    ecg_full_freq: TArray<Double>;
    ecg_full_mag: TArray<Double>;
    ecg_rect_freq: TArray<Double>;
    ecg_rect_mag: TArray<Double>;
    ecg_hann_freq: TArray<Double>;
    ecg_hann_mag: TArray<Double>;
    procedure FFT_Iterative(N: Integer; var X_real, X_imag: TArray<Double>);
    procedure LogMsg(const Msg: string);
    procedure GenerateSignal(NumSamples: Integer);
    procedure PlotTimeDomain;
    procedure DFT_Real(const AInputSignal: TArray<Double>; ASamplingRate: Double;
                       out AFreqAxis, AFreqMag: TArray<Double>);
    procedure FFT_Real(const AInputSignal: TArray<Double>; ASamplingRate: Double;
                       out AFreqAxis, AFreqMag: TArray<Double>);
    procedure PlotFrequencyDomainDFT;
    procedure PlotFrequencyDomainFFT;
    function IsPowerOfTwo(N: Integer): Boolean;
    function BitReverse(k, bits: Integer): Integer;
    procedure ReadECGData(const AFileName: string; out ATime, AML2: TArray<Double>);
    procedure PlotECGTimeDomain;
    procedure GenerateHanningWindow(N: Integer);
    procedure GenerateRectangularWindow(N: Integer);
    procedure PlotTimeAndFrequencyWindows;
    procedure ApplyWindowFunc(const InputSignal, Window: TArray<Double>; out OutputSignal: TArray<Double>);
    procedure PlotDFTResult(const FreqAxis, FreqMag: TArray<Double>; TargetSeries: TBarSeries; const XTitle, YTitle: string);
    procedure CalculateAndPlotECGFrequencies;
    procedure CalculateMeanPowerFrequency;
    procedure CalculateCenterFrequency;
    procedure PlotWindowedECGTimeDomain;
    procedure PlotSegmentedECGWave;

  public
     constructor Create(AOwner: TComponent); override;
  end;

var
  Form17: TForm17;

implementation

{$R *.dfm}

uses System.IOUtils, System.StrUtils;

constructor TForm17.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  SAMPLING_RATE := 256.0;
  RadioButton1.Checked := True;
  ECG_SAMPLING_RATE := 360.0;
  ECG_WAVE_LENGTH_APPROX := 400;
  Label4.Caption := 'Mean Power Frequency : -';
  Label5.Caption := 'Center Frequency : -';
end;

procedure TForm17.LogMsg(const Msg: string);
begin
  if Assigned(LogBox) then
  begin
    LogBox.Items.Add(FormatDateTime('hh:nn:ss', Now) + ' - ' + Msg);
    LogBox.ItemIndex := LogBox.Items.Count - 1;
    Application.ProcessMessages;
  end;
end;

procedure TForm17.GenerateSignal(NumSamples: Integer);
var
  n: Integer;
  t, dt: Double;
begin
  LogMsg(Format('Generating signal with %d samples...', [NumSamples]));
  dt := 1.0 / SAMPLING_RATE;
  SetLength(time_data, NumSamples);
  SetLength(signal_data, NumSamples);
  for n := 0 to NumSamples - 1 do
  begin
    t := n * dt;
    time_data[n] := t;
    signal_data[n] := 3.0 + 5.0 * Sin(2.0 * PI * 0.25 * t);
  end;
  LogMsg('Signal generation complete.');
end;

procedure TForm17.PlotTimeDomain;
var
  i: Integer;
begin
  LogMsg('Plotting time domain signal...');
  LineSeries2.Clear;
  if Length(time_data) = 0 then
  begin
    LogMsg('No time domain data to plot.');
    Exit;
  end;
  LineSeries2.BeginUpdate;
  try
    for i := 0 to High(time_data) do
    begin
      LineSeries2.AddXY(time_data[i], signal_data[i]);
    end;
  finally
    LineSeries2.EndUpdate;
    Chart4.Axes.Bottom.Title.Caption := 'Time (s)';
    Chart4.Axes.Left.Title.Caption := 'Amplitude';
    LogMsg('Time domain plotting complete.');
  end;
end;

procedure TForm17.DFT_Real(const AInputSignal: TArray<Double>; ASamplingRate: Double; out AFreqAxis, AFreqMag: TArray<Double>);
var
  N, k, i: Integer;
  RealPart, ImagPart: Double;
  Angle: Double;
  FreqResolution: Double;
  MaxFreqIndex: Integer;
  Mag: Double;
begin
  N := Length(AInputSignal);
  if N = 0 then
  begin
    SetLength(AFreqAxis, 0);
    SetLength(AFreqMag, 0);
    LogMsg('DFT Error: No input signal.');
    Exit;
  end;
  LogMsg(Format('Calculating DFT for %d samples...', [N]));
  MaxFreqIndex := N div 2;
  SetLength(AFreqAxis, MaxFreqIndex + 1);
  SetLength(AFreqMag, MaxFreqIndex + 1);
  FreqResolution := ASamplingRate / N;
  for k := 0 to MaxFreqIndex do
  begin
    RealPart := 0.0;
    ImagPart := 0.0;
     if N > 0 then
    begin
      for i := Low(AInputSignal) to High(AInputSignal) do
      begin
        Angle := 2.0 * PI * k * i / N;
        RealPart := RealPart + AInputSignal[i] * Cos(Angle);
        ImagPart := ImagPart - AInputSignal[i] * Sin(Angle);
      end;
    end;
    Mag := Sqrt(RealPart*RealPart + ImagPart*ImagPart);
    if (k = 0) or ( (N mod 2 = 0) and (k = MaxFreqIndex) ) then
      AFreqMag[k] := Mag / N
    else
      AFreqMag[k] := 2.0 * Mag / N;
    AFreqAxis[k] := k * FreqResolution;
  end;
  LogMsg('DFT Calculation complete.');
end;

function TForm17.IsPowerOfTwo(N: Integer): Boolean;
begin
  Result := (N > 0) and ((N and (N - 1)) = 0);
end;

function TForm17.BitReverse(k, bits: Integer): Integer;
var
  i, reversed_k: Integer;
begin
  reversed_k := 0;
  for i := 0 to bits - 1 do
  begin
    reversed_k := (reversed_k shl 1) or (k and 1);
    k := k shr 1;
  end;
  Result := reversed_k;
end;

procedure TForm17.FFT_Iterative(N: Integer; var X_real, X_imag: TArray<Double>);
var
  m, stage: Integer;
  blockSize, halfBlockSize, numBlocks: Integer;
  i, j, k: Integer;
  idx1, idx2: Integer;
  angle_base, angle: Double;
  W_real, W_imag: Double;
  temp_real, temp_imag: Double;
begin
  if not IsPowerOfTwo(N) then
     raise Exception.Create('FFT_Iterative requires N to be a power of 2.');
  if (Length(X_real) < N) or (Length(X_imag) < N) then
     raise Exception.Create('FFT_Iterative input arrays too small.');
  m := Round(Log2(N));
  for stage := 0 to m - 1 do
  begin
    blockSize := 1 shl (stage + 1);
    halfBlockSize := blockSize div 2;
    angle_base := -PI / halfBlockSize;
    k := 0;
    while k < N do
    begin
      W_real := 1.0;
      W_imag := 0.0;
      for j := 0 to halfBlockSize - 1 do
      begin
        idx1 := k + j;
        idx2 := idx1 + halfBlockSize;
        if (idx1 >= N) or (idx2 >= N) then
        begin
            raise Exception.CreateFmt('FFT Iterative Range Error: idx1=%d or idx2=%d >= N=%d (Stage=%d, k=%d, j=%d)',[idx1, idx2, N, stage, k, j]);
        end;
        temp_real := W_real * X_real[idx2] - W_imag * X_imag[idx2];
        temp_imag := W_real * X_imag[idx2] + W_imag * X_real[idx2];
        X_real[idx2] := X_real[idx1] - temp_real;
        X_imag[idx2] := X_imag[idx1] - temp_imag;
        X_real[idx1] := X_real[idx1] + temp_real;
        X_imag[idx1] := X_imag[idx1] + temp_imag;
        angle := angle_base * (j + 1);
        W_real := Cos(angle);
        W_imag := Sin(angle);
      end;
      k := k + blockSize;
    end;
  end;
end;

procedure TForm17.FFT_Real(const AInputSignal: TArray<Double>; ASamplingRate: Double; out AFreqAxis, AFreqMag: TArray<Double>);
var
  N, i, bits, MaxFreqIndex: Integer;
  X_real, X_imag: TArray<Double>;
  FreqResolution: Double;
  Mag: Double;
  reversed_i: Integer;
  HighIndexSignal: Integer;
begin
  N := Length(AInputSignal);
  if N = 0 then
  begin
    SetLength(AFreqAxis, 0); SetLength(AFreqMag, 0);
    LogMsg('FFT Error: No input signal.');
    Exit;
  end;
  if not IsPowerOfTwo(N) then
  begin
    SetLength(AFreqAxis, 0); SetLength(AFreqMag, 0);
    LogMsg(Format('FFT Error: Input size (%d) is not a power of 2.', [N]));
    Exit;
  end;
  LogMsg(Format('Calculating FFT for %d samples...', [N]));
  HighIndexSignal := High(AInputSignal);
  SetLength(X_real, N);
  SetLength(X_imag, N);
  bits := Round(Log2(N));
  for i := 0 to N - 1 do
  begin
    reversed_i := BitReverse(i, bits);
    if (i >= 0) and (i <= HighIndexSignal) and (reversed_i >= 0) and (reversed_i < N) then
    begin
      X_real[reversed_i] := AInputSignal[i];
      X_imag[reversed_i] := 0.0;
    end
    else
    begin
      LogMsg(Format('FFT Bit Reversal Range Error Prevented: i=%d, reversed_i=%d, N=%d', [i, reversed_i, N]));
      SetLength(AFreqAxis, 0); SetLength(AFreqMag, 0);
      Exit;
    end;
  end;
  try
    FFT_Iterative(N, X_real, X_imag);
  except
    on E: Exception do
    begin
       LogMsg('FFT Iterative Error: ' + E.Message);
       SetLength(AFreqAxis, 0); SetLength(AFreqMag, 0);
       Exit;
    end;
  end;
  MaxFreqIndex := N div 2;
  if MaxFreqIndex < 0 then MaxFreqIndex := 0;
  SetLength(AFreqAxis, MaxFreqIndex + 1);
  SetLength(AFreqMag, MaxFreqIndex + 1);
  FreqResolution := ASamplingRate / N;
  for i := 0 to MaxFreqIndex do
  begin
    if (i >= 0) and (i < N) and (i <= High(AFreqMag)) then
    begin
      Mag := Sqrt(Sqr(X_real[i]) + Sqr(X_imag[i]));
      if (i = 0) or ( (N mod 2 = 0) and (i = MaxFreqIndex) ) then
        AFreqMag[i] := Mag / N
      else
        AFreqMag[i] := 2.0 * Mag / N;
      AFreqAxis[i] := i * FreqResolution;
    end
    else
    begin
       LogMsg(Format('FFT Magnitude Calc Range Error Prevented: i=%d, N=%d, MaxFreqIndex=%d', [i, N, MaxFreqIndex]));
       SetLength(AFreqAxis, 0); SetLength(AFreqMag, 0);
       Exit;
    end;
  end;
  LogMsg('FFT Calculation complete.');
end;

procedure TForm17.PlotFrequencyDomainDFT;
var
  i: Integer;
begin
  LogMsg('Plotting DFT frequency domain...');
  LineSeries1.Clear;
  if Length(freq_axis_dft) = 0 then
  begin
    LogMsg('No DFT data to plot.');
    Exit;
  end;
  LineSeries1.BeginUpdate;
  try
    for i := 0 to High(freq_axis_dft) do
    begin
      LineSeries1.AddXY(freq_axis_dft[i], mag_dft[i]);
    end;
  finally
    LineSeries1.EndUpdate;
    Chart2.Axes.Bottom.Title.Caption := 'Frequency (Hz)';
    Chart2.Axes.Left.Title.Caption := 'DFT Magnitude';
    LogMsg('DFT frequency domain plotting complete.');
  end;
end;

procedure TForm17.PlotFrequencyDomainFFT;
var
  i: Integer;
begin
  LogMsg('Plotting FFT frequency domain...');
  BarSeries1.Clear;
  if Length(freq_axis_fft) = 0 then
  begin
    LogMsg('No FFT data to plot.');
    Exit;
  end;
  BarSeries1.BeginUpdate;
  try
    for i := 0 to High(freq_axis_fft) do
    begin
      BarSeries1.AddXY(freq_axis_fft[i], mag_fft[i]);
    end;
  finally
    BarSeries1.EndUpdate;
    Chart3.Axes.Bottom.Title.Caption := 'Frequency (Hz)';
    Chart3.Axes.Left.Title.Caption := 'FFT Magnitude';
    LogMsg('FFT frequency domain plotting complete.');
  end;
end;

procedure TForm17.Sample512Click(Sender: TObject);
const NumSamples = 512;
begin
  LogMsg(Format('Generate %d Samples button clicked.', [NumSamples]));
  GenerateSignal(NumSamples);
  PlotTimeDomain;
  LineSeries1.Clear;
  BarSeries1.Clear;
  SetLength(freq_axis_dft, 0); SetLength(mag_dft, 0);
  SetLength(freq_axis_fft, 0); SetLength(mag_fft, 0);
end;

procedure TForm17.Sample1024Click(Sender: TObject);
const NumSamples = 1024;
begin
  LogMsg(Format('Generate %d Samples button clicked.', [NumSamples]));
  GenerateSignal(NumSamples);
  PlotTimeDomain;
  LineSeries1.Clear;
  BarSeries1.Clear;
  SetLength(freq_axis_dft, 0); SetLength(mag_dft, 0);
  SetLength(freq_axis_fft, 0); SetLength(mag_fft, 0);
end;

procedure TForm17.Sample2048Click(Sender: TObject);
const NumSamples = 2048;
begin
  LogMsg(Format('Generate %d Samples button clicked.', [NumSamples]));
  GenerateSignal(NumSamples);
  PlotTimeDomain;
  LineSeries1.Clear;
  BarSeries1.Clear;
  SetLength(freq_axis_dft, 0); SetLength(mag_dft, 0);
  SetLength(freq_axis_fft, 0); SetLength(mag_fft, 0);
end;

procedure TForm17.AnalyzeButtonClick(Sender: TObject);
begin
  LogMsg('Analyze button clicked.');
  if Length(signal_data) = 0 then
  begin
    LogMsg('Error: No signal generated. Please generate a signal first.');
    Exit;
  end;
  if RadioButton1.Checked then
  begin
    LogMsg('Analyzing using DFT...');
    try
      DFT_Real(signal_data, SAMPLING_RATE, freq_axis_dft, mag_dft);
      PlotFrequencyDomainDFT;
    except
      on E: Exception do LogMsg('DFT Error: ' + E.Message);
    end;
  end
  else if RadioButton2.Checked then
  begin
     LogMsg('Analyzing using FFT...');
     try
       FFT_Real(signal_data, SAMPLING_RATE, freq_axis_fft, mag_fft);
       PlotFrequencyDomainFFT;
     except
       on E: Exception do LogMsg('FFT Error: ' + E.Message);
     end;
  end
  else
  begin
    LogMsg('Error: No analysis method (DFT/FFT) selected.');
  end;
end;

procedure TForm17.ClearButtonClick(Sender: TObject);
begin
  LogMsg('Clear button clicked.');
  SetLength(time_data, 0);
  SetLength(signal_data, 0);
  SetLength(freq_axis_dft, 0);
  SetLength(mag_dft, 0);
  SetLength(freq_axis_fft, 0);
  SetLength(mag_fft, 0);
  LineSeries2.Clear;
  LineSeries1.Clear;
  BarSeries1.Clear;
  Label4.Caption := 'Mean Power Frequency : -';
  Label5.Caption := 'Center Frequency : -';
  LogMsg('Cleared all data and plots.');
end;

procedure TForm17.ReadECGData(const AFileName: string; out ATime, AML2: TArray<Double>);
var
  LFileStream: TStreamReader;
  LLine: string;
  LParts: TArray<string>;
  LFormatSettings: TFormatSettings;
  i, Count: Integer;
begin
  LogMsg('Reading ECG data from: ' + AFileName);
  LFormatSettings := TFormatSettings.Invariant;
  SetLength(ATime, 0);
  SetLength(AML2, 0);
  Count := 0;
  LFileStream := TStreamReader.Create(AFileName);
  try
    if not LFileStream.EndOfStream then
      LFileStream.ReadLine;
    while not LFileStream.EndOfStream do
    begin
      LLine := LFileStream.ReadLine;
      if Trim(LLine) = '' then Continue;
      LParts := SplitString(LLine, ',');
      if Length(LParts) >= 3 then
      begin
        Inc(Count);
        SetLength(ATime, Count);
        SetLength(AML2, Count);
        try
          ATime[Count - 1] := StrToFloat(LParts[1], LFormatSettings);
          AML2[Count - 1]  := StrToFloat(LParts[2], LFormatSettings);
        except
          on E: Exception do
          begin
            LogMsg(Format('Error parsing line %d: %s. Stopping read.', [Count + 1, E.Message]));
            SetLength(ATime, Count - 1);
            SetLength(AML2, Count - 1);
            Exit;
          end;
        end;
      end
      else
      begin
         LogMsg(Format('Warning: Skipping line %d due to unexpected number of columns (%d).', [Count + 1, Length(LParts)]));
      end;
    end;
    LogMsg(Format('Successfully read %d data points.', [Count]));
  finally
    LFileStream.Free;
  end;
end;

procedure TForm17.PlotECGTimeDomain;
var
  i: Integer;
begin
  LogMsg('Plotting ECG time domain...');
  ECGTimeDomain.Clear;
  if Length(ecg_ml2_raw) = 0 then
  begin
    LogMsg('No ECG data to plot.');
    Exit;
  end;
  ECGTimeDomain.BeginUpdate;
  try
    for i := 0 to High(ecg_ml2_raw) do
    begin
      ECGTimeDomain.AddXY(i, ecg_ml2_raw[i]);
    end;
  finally
    ECGTimeDomain.EndUpdate;
    LogMsg('ECG time domain plotting complete.');
  end;
end;

procedure TForm17.LoadECGClick(Sender: TObject);
begin
  OpenDialog1.Filter := 'CSV Files (*.csv)|*.csv|All Files (*.*)|*.*';
  OpenDialog1.Title := 'Select ECG Data File (CSV)';
  if OpenDialog1.Execute then
  begin
    LogMsg('Load ECG button clicked.');
    SetLength(ecg_time, 0);
    SetLength(ecg_ml2_raw, 0);
    SetLength(hanning_window, 0);
    SetLength(rectangular_window, 0);
    SetLength(ecg_ml2_hanning, 0);
    SetLength(ecg_ml2_rectangular, 0);
    SetLength(ecg_wave_freq, 0); SetLength(ecg_wave_mag, 0);
    SetLength(ecg_full_freq, 0); SetLength(ecg_full_mag, 0);
    SetLength(ecg_rect_freq, 0); SetLength(ecg_rect_mag, 0);
    SetLength(ecg_hann_freq, 0); SetLength(ecg_hann_mag, 0);
    ECGTimeDomain.Clear;
    HanningFR.Clear;
    WindowFR.Clear;
    PlotWaveECGFreqDomain.Clear;
    PlotFullECGFreqDomain.Clear;
    ECGRectangularFD.Clear;
    ECGHanningFD.Clear;
    try
      ReadECGData(OpenDialog1.FileName, ecg_time, ecg_ml2_raw);
      if Length(ecg_ml2_raw) > 0 then
      begin
        PlotECGTimeDomain;
      end
      else
      begin
        LogMsg('No ECG data loaded from file.');
      end;
    except
      on E: Exception do
      begin
        LogMsg('Error loading ECG file: ' + E.Message);
        SetLength(ecg_time, 0);
        SetLength(ecg_ml2_raw, 0);
      end;
    end;
  end
end;

procedure TForm17.GenerateHanningWindow(N: Integer);
var
  i: Integer;
  N_minus_1: Double;
begin
  SetLength(hanning_window, N);
  N_minus_1 := N - 1;
  for i := 0 to N - 1 do
  begin
    hanning_window[i] := 0.5 * (1.0 - Cos(2.0 * PI * i / N_minus_1));
  end;
  LogMsg('Hanning window generated.');
end;

procedure TForm17.GenerateRectangularWindow(N: Integer);
var
  i: Integer;
begin
  LogMsg(Format('Generating Rectangular window (N=%d)...', [N]));
  SetLength(rectangular_window, N);
  for i := 0 to N - 1 do
  begin
    rectangular_window[i] := 1.0;
  end;
  if N > 1 then rectangular_window[N div 2] := 1.5;
  LogMsg('Rectangular window generated.');
end;

procedure TForm17.GenerateWindowClick(Sender: TObject);
var
  SignalLength: Integer;
  DummyFs: Double;
  PaddingFactor: Integer;
  PaddedLength: Integer;
  padded_rect_window: TArray<Double>;
  i: Integer;
begin
  LogMsg('Generate Window button clicked.');
  SignalLength := Length(ecg_ml2_raw);
  if SignalLength = 0 then
  begin
    LogMsg('Error: Load ECG data first before generating windows.');
    Exit;
  end;
  GenerateHanningWindow(SignalLength);
  GenerateRectangularWindow(SignalLength);
  if Length(rectangular_window) > 0 then
  begin
    PaddingFactor := 8;
    PaddedLength := SignalLength * PaddingFactor;
    LogMsg(Format('Zero-padding rectangular window from %d to %d samples...', [SignalLength, PaddedLength]));
    SetLength(padded_rect_window, PaddedLength);
    for i := 0 to SignalLength - 1 do
      padded_rect_window[i] := rectangular_window[i];
    LogMsg('Calculating DFT of Zero-Padded Rectangular Window...');
    DummyFs := 2.0;
    DFT_Real(padded_rect_window, DummyFs, rect_win_freq, rect_win_mag);
    LogMsg('DFT of Zero-Padded Rectangular Window calculated.');
  end;
  PlotTimeAndFrequencyWindows;
end;

procedure TForm17.ApplyWindowFunc(const InputSignal, Window: TArray<Double>; out OutputSignal: TArray<Double>);
var
  i: Integer;
  N_sig, N_win: Integer;
begin
  N_sig := Length(InputSignal);
  N_win := Length(Window);
  if (N_sig = 0) or (N_win = 0) then
  begin
    LogMsg('ApplyWindowFunc Error: Input signal or window is empty.');
    SetLength(OutputSignal, 0);
    Exit;
  end;
  if N_sig <> N_win then
  begin
     LogMsg(Format('ApplyWindowFunc Error: Signal length (%d) does not match window length (%d).', [N_sig, N_win]));
     SetLength(OutputSignal, 0);
     Exit;
  end;
  SetLength(OutputSignal, N_sig);
  for i := 0 to N_sig - 1 do
  begin
    OutputSignal[i] := InputSignal[i] * Window[i];
  end;
end;

procedure TForm17.PlotTimeAndFrequencyWindows;
var
  i: Integer;
  norm_freq: Double;
begin
  LogMsg('Plotting window functions (Hanning Time, Rect Freq)...');
  HanningFR.Clear;
  WindowFR.Clear;
  if Length(hanning_window) > 0 then
  begin
    HanningFR.BeginUpdate;
    try
      for i := 0 to High(hanning_window) do
      begin
        HanningFR.AddXY(i, hanning_window[i]);
      end;
    finally
      HanningFR.EndUpdate;
      LogMsg('Hanning window (Time) plotted.');
    end;
  end else LogMsg('No Hanning window data to plot.');
  if Length(rect_win_freq) > 0 then
  begin
    WindowFR.BeginUpdate;
    try
      for i := High(rect_win_freq) downto 1 do
      begin
        if i <= High(rect_win_mag) then
        begin
          norm_freq := rect_win_freq[i] / 2.0;
          WindowFR.AddXY(-norm_freq, rect_win_mag[i]);
        end;
      end;
      for i := 0 to High(rect_win_freq) do
      begin
        if i <= High(rect_win_mag) then
        begin
          norm_freq := rect_win_freq[i] / 2.0;
          WindowFR.AddXY(norm_freq, rect_win_mag[i]);
        end else Break;
      end;
    finally
      WindowFR.EndUpdate;
      LogMsg('Rectangular window (Frequency Response) plotted.');
    end;
  end else LogMsg('No Rectangular window frequency data to plot.');
end;

procedure TForm17.PlotDFTResult(const FreqAxis, FreqMag: TArray<Double>; TargetSeries: TBarSeries; const XTitle, YTitle: string);
var
  i: Integer;
begin
  TargetSeries.Clear;
  if Length(FreqAxis) = 0 then
  begin
    Exit;
  end;
  TargetSeries.BeginUpdate;
  try
    for i := 0 to High(FreqAxis) do
    begin
      TargetSeries.AddXY(FreqAxis[i], FreqMag[i]);
    end;
    for i := 1 to High(FreqAxis) do
    begin
       if i <= High(FreqMag) then
          TargetSeries.AddXY(-FreqAxis[i], FreqMag[i]);
    end;
  finally
    TargetSeries.EndUpdate;
  end;
end;

procedure TForm17.CalculateAndPlotECGFrequencies;
var
  ecg_wave_segment: TArray<Double>;
  i, N_wave: Integer;
begin
  LogMsg('Calculating and plotting ECG frequency domains...');
  N_wave := Min(ECG_WAVE_LENGTH_APPROX, Length(ecg_ml2_raw));
  if N_wave > 0 then
  begin
    LogMsg(Format('Analyzing first %d samples (one wave)...', [N_wave]));
    SetLength(ecg_wave_segment, N_wave);
    for i := 0 to N_wave - 1 do
      ecg_wave_segment[i] := ecg_ml2_raw[i];
    DFT_Real(ecg_wave_segment, ECG_SAMPLING_RATE, ecg_wave_freq, ecg_wave_mag);
    PlotDFTResult(ecg_wave_freq, ecg_wave_mag, PlotWaveECGFreqDomain, 'Frequency (Hz)', 'Magnitude');
    LogMsg('DFT of one wave plotted.');
  end else LogMsg('Skipping DFT of one wave (not enough data).');
  LogMsg('Analyzing full raw signal...');
  DFT_Real(ecg_ml2_raw, ECG_SAMPLING_RATE, ecg_full_freq, ecg_full_mag);
  PlotDFTResult(ecg_full_freq, ecg_full_mag, PlotFullECGFreqDomain, 'Frequency (Hz)', 'Magnitude');
  LogMsg('DFT of full signal plotted.');
  if Length(ecg_ml2_rectangular) > 0 then
  begin
    LogMsg('Analyzing rectangular windowed signal...');
    DFT_Real(ecg_ml2_rectangular, ECG_SAMPLING_RATE, ecg_rect_freq, ecg_rect_mag);
    PlotDFTResult(ecg_rect_freq, ecg_rect_mag, ECGRectangularFD, 'Frequency (Hz)', 'Magnitude');
    LogMsg('DFT of rectangular windowed signal plotted.');
  end else LogMsg('Skipping DFT of rectangular windowed signal (no data).');
  if Length(ecg_ml2_hanning) > 0 then
  begin
    LogMsg('Analyzing Hanning windowed signal...');
    DFT_Real(ecg_ml2_hanning, ECG_SAMPLING_RATE, ecg_hann_freq, ecg_hann_mag);
    PlotDFTResult(ecg_hann_freq, ecg_hann_mag, ECGHanningFD, 'Frequency (Hz)', 'Magnitude');
    LogMsg('DFT of Hanning windowed signal plotted.');
  end else LogMsg('Skipping DFT of Hanning windowed signal (no data).');
  LogMsg('Frequency domain analysis complete.');
end;

procedure TForm17.ApplyWindowClick(Sender: TObject);
begin
  LogMsg('Apply Window button clicked.');
  if Length(ecg_ml2_raw) = 0 then
  begin
    LogMsg('Error: Load ECG data first.');
    Exit;
  end;
  if (Length(rectangular_window) = 0) or (Length(hanning_window) = 0) then
  begin
     LogMsg('Error: Generate windows first.');
     Exit;
  end;
   if (Length(rectangular_window) <> Length(ecg_ml2_raw)) or
      (Length(hanning_window) <> Length(ecg_ml2_raw)) then
   begin
      LogMsg('Error: Window length does not match ECG data length. Regenerate windows.');
      Exit;
   end;
  LogMsg('Applying windows to ECG signal...');
  ApplyWindowFunc(ecg_ml2_raw, rectangular_window, ecg_ml2_rectangular);
  ApplyWindowFunc(ecg_ml2_raw, hanning_window, ecg_ml2_hanning);
  LogMsg('Windows applied.');
  CalculateAndPlotECGFrequencies;
  CalculateMeanPowerFrequency;
  CalculateCenterFrequency;
  PlotWindowedECGTimeDomain;
  PlotSegmentedECGWave;
end;

procedure TForm17.PlotWindowedECGTimeDomain;
var
  i: Integer;
begin
  LogMsg('Plotting windowed ECG signals in time domain...');
  HanningTD.Clear;
  RectTD.Clear;

  if (Length(ecg_ml2_hanning) = 0) or (Length(ecg_ml2_rectangular) = 0) then
  begin
    LogMsg('No windowed ECG data to plot.');
    Exit;
  end;

  HanningTD.BeginUpdate;
  try
    for i := 0 to High(ecg_ml2_hanning) do
    begin
      HanningTD.AddXY(i, ecg_ml2_hanning[i]);
    end;
  finally
    HanningTD.EndUpdate;
  end;

  RectTD.BeginUpdate;
  try
    for i := 0 to High(ecg_ml2_rectangular) do
    begin
      RectTD.AddXY(i, ecg_ml2_rectangular[i]);
    end;
  finally
    RectTD.EndUpdate;
  end;

  LogMsg('Windowed ECG time domain plotting complete.');
end;

procedure TForm17.PlotSegmentedECGWave;
const
  P_WAVE_END = 120;
  QRS_COMPLEX_END = 160;
  ECG_WAVE_DURATION_SAMPLES = 540;
var
  i: Integer;
  MaxIndex: Integer;
begin
  LogMsg('Plotting segmented ECG wave...');

  SegmentedPHanning.Clear;
  SegmentedQRSHanning.Clear;
  SegmentedTHanning.Clear;
  SegmentedPRect.Clear;
  SegmentedQRSRect.Clear;
  SegmentedTRect.Clear;

  if (Length(ecg_ml2_hanning) < ECG_WAVE_DURATION_SAMPLES) or (Length(ecg_ml2_rectangular) < ECG_WAVE_DURATION_SAMPLES) then
  begin
    LogMsg(Format('Not enough data for segmentation. Required: %d, Available: %d', [ECG_WAVE_DURATION_SAMPLES, Length(ecg_ml2_hanning)]));
    Exit;
  end;

  MaxIndex := ECG_WAVE_DURATION_SAMPLES - 1;

  SegmentedPHanning.BeginUpdate;
  SegmentedQRSHanning.BeginUpdate;
  SegmentedTHanning.BeginUpdate;
  try
    for i := 100 to 319 do
      SegmentedPHanning.AddXY(i, ecg_ml2_hanning[i]);

    for i := 320 + 1 to 400 do
      SegmentedQRSHanning.AddXY(i, ecg_ml2_hanning[i]);

    for i := 400 + 1 to 500 do
      SegmentedTHanning.AddXY(i, ecg_ml2_hanning[i]);
  finally
    SegmentedPHanning.EndUpdate;
    SegmentedQRSHanning.EndUpdate;
    SegmentedTHanning.EndUpdate;
  end;

  SegmentedPRect.BeginUpdate;
  SegmentedQRSRect.BeginUpdate;
  SegmentedTRect.BeginUpdate;
  try
    for i := 0 to 50 do
      SegmentedPRect.AddXY(i, ecg_ml2_rectangular[i]);

    for i := 50 + 1 to 100 do
      SegmentedQRSRect.AddXY(i, ecg_ml2_rectangular[i]);

    for i := 100 + 1 to 200 do
      SegmentedTRect.AddXY(i, ecg_ml2_rectangular[i]);
  finally
    SegmentedPRect.EndUpdate;
    SegmentedQRSRect.EndUpdate;
    SegmentedTRect.EndUpdate;
  end;

  LogMsg('ECG wave segmentation plotting complete.');
end;


procedure TForm17.CalculateMeanPowerFrequency;
var
  k: Integer;
  numerator, denominator, power, mpf: Double;
begin
  LogMsg('Calculating Mean Power Frequency (MPF)...');
  if Length(ecg_full_freq) = 0 then
  begin
    LogMsg('MPF Calculation Error: No full signal DFT results available.');
    Exit;
  end;
  numerator := 0.0;
  denominator := 0.0;
  for k := 0 to High(ecg_full_freq) do
  begin
    if k <= High(ecg_full_mag) then
    begin
        power := Sqr(ecg_full_mag[k]);
        numerator := numerator + (ecg_full_freq[k] * power);
        denominator := denominator + power;
    end
    else
    begin
        LogMsg(Format('MPF Calc Warning: Index mismatch between freq axis and mag at k=%d.', [k]));
        Break;
    end;
  end;
  mpf := numerator / denominator;
  LogMsg(Format('Mean Power Frequency (MPF) = %.4f Hz', [mpf]));
  Label4.Caption := Format('Mean Power Frequency : %.4f Hz', [mpf]);
  Label4.Refresh;
end;

procedure TForm17.CalculateCenterFrequency;
var
  k, max_index: Integer;
  max_mag: Double;
  center_freq: Double;
begin
  LogMsg('Calculating Center Frequency (Peak Magnitude)...');
  if Length(ecg_full_mag) < 2 then
  begin
    LogMsg('Center Frequency Calculation Error: Not enough DFT results to find a non-DC peak.');
    Label5.Caption := 'Center Frequency : N/A';
    Exit;
  end;

  max_mag := -1.0;
  max_index := -1;

  for k := 1 to High(ecg_full_mag) do
  begin
    if ecg_full_mag[k] > max_mag then
    begin
      max_mag := ecg_full_mag[k];
      max_index := k;
    end;
  end;

  if (max_index > 0) and (max_index <= High(ecg_full_freq)) then
  begin
    center_freq := ecg_full_freq[max_index];
    LogMsg(Format('Center Frequency (Peak) found at %.4f Hz', [center_freq]));
    Label5.Caption := Format('Center Frequency : %.4f Hz', [center_freq]);
  end
  else
  begin
    LogMsg('Center Frequency Calculation Error: Could not determine a non-DC peak frequency.');
    Label5.Caption := 'Center Frequency : Not Found';
  end;
  Label5.Refresh;
end;
end.
