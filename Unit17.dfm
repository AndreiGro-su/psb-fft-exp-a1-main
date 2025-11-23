object Form17: TForm17
  Left = 0
  Top = 0
  Caption = 'Form17'
  ClientHeight = 900
  ClientWidth = 1470
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poDesigned
  TextHeight = 15
  object Label1: TLabel
    Left = 564
    Top = 739
    Width = 20
    Height = 15
    Caption = 'Log'
  end
  object LogBox: TListBox
    Left = 12
    Top = 760
    Width = 1105
    Height = 57
    Enabled = False
    ItemHeight = 15
    TabOrder = 0
    Visible = False
  end
  object PageControl1: TPageControl
    Left = 8
    Top = 8
    Width = 1401
    Height = 725
    ActivePage = TabSheet2
    TabOrder = 1
    object TabSheet1: TTabSheet
      Caption = 'Analog Sine Signal Analysis'
      object GroupBox1: TGroupBox
        Left = 488
        Top = 3
        Width = 609
        Height = 689
        Caption = 'Domain Responses'
        TabOrder = 0
        object Chart2: TChart
          Left = 15
          Top = 280
          Width = 400
          Height = 250
          Legend.Visible = False
          Title.Text.Strings = (
            'Frequency Domain of Signal x(t)=3.0+5.0*sin(2*pi*0.25*t)')
          View3D = False
          TabOrder = 0
          DefaultCanvas = 'TGDIPlusCanvas'
          ColorPaletteIndex = 13
          object LineSeries1: TBarSeries
            HoverElement = []
            BarBrush.BackColor = clDefault
            Marks.Visible = False
            Marks.Callout.Length = 8
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Bar'
            YValues.Order = loNone
          end
        end
        object Chart3: TChart
          Left = 15
          Top = 24
          Width = 400
          Height = 250
          Legend.Visible = False
          Title.Text.Strings = (
            'Frequency Domain of Signal x(t)=3.0+5.0*sin(2*pi*0.25*t)')
          View3D = False
          TabOrder = 1
          DefaultCanvas = 'TGDIPlusCanvas'
          ColorPaletteIndex = 13
          object BarSeries1: TBarSeries
            HoverElement = []
            BarBrush.BackColor = clDefault
            Marks.Visible = False
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Bar'
            YValues.Order = loNone
          end
        end
      end
      object GroupBox2: TGroupBox
        Left = 0
        Top = 3
        Width = 430
        Height = 689
        Caption = 'Initialization'
        TabOrder = 4
        object Label2: TLabel
          Left = 136
          Top = 13
          Width = 150
          Height = 15
          Caption = ' x(t)=3.0+5.0*sin(2*pi*0.25*t)'
        end
        object Label3: TLabel
          Left = 13
          Top = 161
          Width = 73
          Height = 15
          Caption = 'Analyze using'
        end
        object RadioButton1: TRadioButton
          Left = 13
          Top = 182
          Width = 113
          Height = 17
          Caption = 'FFT'
          Checked = True
          TabOrder = 0
          TabStop = True
        end
        object RadioButton2: TRadioButton
          Left = 13
          Top = 205
          Width = 113
          Height = 17
          Caption = 'DFT'
          TabOrder = 1
        end
        object ClearButton: TButton
          Left = 13
          Top = 228
          Width = 400
          Height = 25
          Caption = 'Clear'
          TabOrder = 2
          OnClick = ClearButtonClick
        end
        object AnalyzeButton: TButton
          Left = 13
          Top = 65
          Width = 400
          Height = 25
          Caption = 'Analyze!'
          TabOrder = 3
          OnClick = AnalyzeButtonClick
        end
      end
      object Sample512: TButton
        Left = 293
        Top = 37
        Width = 120
        Height = 25
        Cancel = True
        Caption = '512 Samples'
        TabOrder = 1
        OnClick = Sample512Click
      end
      object Sample1024: TButton
        Left = 148
        Top = 37
        Width = 139
        Height = 25
        Caption = '1024 Samples'
        TabOrder = 2
        OnClick = Sample1024Click
      end
      object Sample2048: TButton
        Left = 13
        Top = 37
        Width = 133
        Height = 25
        Caption = '2048 Samples'
        TabOrder = 3
        OnClick = Sample2048Click
      end
      object Chart4: TChart
        Left = 13
        Top = 271
        Width = 400
        Height = 250
        Legend.Visible = False
        Title.Text.Strings = (
          'Time Domain of Signal x(t)=3.0+5.0*sin(2*pi*0.25*t)')
        View3D = False
        TabOrder = 5
        DefaultCanvas = 'TGDIPlusCanvas'
        ColorPaletteIndex = 13
        object LineSeries2: TLineSeries
          HoverElement = [heCurrent]
          Brush.BackColor = clDefault
          Pointer.InflateMargins = True
          Pointer.Style = psRectangle
          XValues.Name = 'X'
          XValues.Order = loAscending
          YValues.Name = 'Y'
          YValues.Order = loNone
        end
      end
    end
    object TabSheet2: TTabSheet
      Caption = 'ECG Signal Analysis'
      ImageIndex = 1
      object GroupBox3: TGroupBox
        Left = 16
        Top = 3
        Width = 425
        Height = 689
        Caption = 'Initialization'
        TabOrder = 0
        object Label4: TLabel
          Left = 232
          Top = 59
          Width = 138
          Height = 15
          Caption = 'Mean Power Frequency : -'
        end
        object Label5: TLabel
          Left = 232
          Top = 80
          Width = 107
          Height = 15
          Caption = 'Center Frequency : -'
        end
        object LoadECG: TButton
          Left = 16
          Top = 24
          Width = 161
          Height = 25
          Caption = 'LoadECG'
          TabOrder = 0
          OnClick = LoadECGClick
        end
        object Chart10: TChart
          Left = 16
          Top = 404
          Width = 393
          Height = 250
          Legend.Visible = False
          Title.Text.Strings = (
            'Rectangular Window Response (Zoom in)')
          View3D = False
          TabOrder = 1
          DefaultCanvas = 'TGDIPlusCanvas'
          ColorPaletteIndex = 13
          object WindowFR: TLineSeries
            HoverElement = [heCurrent]
            Brush.BackColor = clDefault
            Pointer.InflateMargins = True
            Pointer.Style = psRectangle
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Y'
            YValues.Order = loNone
          end
        end
        object Chart9: TChart
          Left = 16
          Top = 132
          Width = 393
          Height = 250
          Legend.Visible = False
          Title.Text.Strings = (
            'Hanning Window Response')
          View3D = False
          TabOrder = 2
          DefaultCanvas = 'TGDIPlusCanvas'
          ColorPaletteIndex = 13
          object HanningFR: TLineSeries
            HoverElement = [heCurrent]
            Brush.BackColor = clDefault
            Pointer.InflateMargins = True
            Pointer.Style = psRectangle
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Y'
            YValues.Order = loNone
          end
        end
        object GenerateWindow: TButton
          Left = 16
          Top = 55
          Width = 161
          Height = 25
          Caption = 'Generate Window'
          TabOrder = 3
          OnClick = GenerateWindowClick
        end
        object ApplyWindow: TButton
          Left = 16
          Top = 86
          Width = 161
          Height = 25
          Caption = 'Apply!'
          TabOrder = 4
          OnClick = ApplyWindowClick
        end
      end
      object GroupBox4: TGroupBox
        Left = 469
        Top = 3
        Width = 921
        Height = 689
        Caption = 'Responses'
        TabOrder = 1
        object Chart1: TChart
          Left = 239
          Top = 32
          Width = 218
          Height = 201
          Legend.Visible = False
          Title.Text.Strings = (
            'ECG Signal Frequency Domain')
          View3D = False
          TabOrder = 0
          DefaultCanvas = 'TGDIPlusCanvas'
          ColorPaletteIndex = 13
          object PlotFullECGFreqDomain: TBarSeries
            HoverElement = []
            BarBrush.BackColor = clDefault
            Marks.Visible = False
            Marks.Callout.Length = 8
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Bar'
            YValues.Order = loNone
          end
        end
        object Chart5: TChart
          Left = 16
          Top = 32
          Width = 217
          Height = 201
          Legend.Visible = False
          Title.Text.Strings = (
            'ECG Data Frequency Domain after Hanning Windowing')
          View3D = False
          TabOrder = 1
          DefaultCanvas = 'TGDIPlusCanvas'
          ColorPaletteIndex = 13
          object ECGHanningFD: TBarSeries
            HoverElement = []
            BarBrush.BackColor = clDefault
            Marks.Visible = False
            Marks.Callout.Length = 8
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Bar'
            YValues.Order = loNone
          end
        end
        object Chart7: TChart
          Left = 16
          Top = 464
          Width = 442
          Height = 201
          Legend.Visible = False
          Title.Text.Strings = (
            'ECG Signal in Time Domain')
          View3D = False
          TabOrder = 2
          DefaultCanvas = 'TGDIPlusCanvas'
          ColorPaletteIndex = 13
          object ECGTimeDomain: TLineSeries
            HoverElement = [heCurrent]
            Brush.BackColor = clDefault
            Pointer.InflateMargins = True
            Pointer.Style = psRectangle
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Y'
            YValues.Order = loNone
          end
        end
        object Chart6: TChart
          Left = 16
          Top = 247
          Width = 217
          Height = 201
          Legend.Visible = False
          Title.Text.Strings = (
            'ECG Data Frequency Domain after Rectangular Windowing')
          View3D = False
          TabOrder = 3
          DefaultCanvas = 'TGDIPlusCanvas'
          ColorPaletteIndex = 13
          object ECGRectangularFD: TBarSeries
            HoverElement = []
            BarBrush.BackColor = clDefault
            Marks.Visible = False
            Marks.Callout.Length = 8
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Bar'
            YValues.Order = loNone
          end
        end
        object Chart8: TChart
          Left = 239
          Top = 247
          Width = 218
          Height = 201
          Legend.Visible = False
          Title.Text.Strings = (
            'One ECG Wave Frequency Domain')
          View3D = False
          TabOrder = 4
          DefaultCanvas = 'TGDIPlusCanvas'
          ColorPaletteIndex = 13
          object PlotWaveECGFreqDomain: TBarSeries
            HoverElement = []
            BarBrush.BackColor = clDefault
            Marks.Visible = False
            Marks.Callout.Length = 8
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Bar'
            YValues.Order = loNone
          end
        end
        object Chart11: TChart
          Left = 464
          Top = 464
          Width = 441
          Height = 201
          Legend.Visible = False
          Title.Text.Strings = (
            'Hanning vs Rectangular window')
          View3D = False
          TabOrder = 5
          DefaultCanvas = 'TGDIPlusCanvas'
          ColorPaletteIndex = 13
          object HanningTD: TLineSeries
            HoverElement = [heCurrent]
            Brush.BackColor = clDefault
            Pointer.InflateMargins = True
            Pointer.Style = psRectangle
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Y'
            YValues.Order = loNone
          end
          object RectTD: TLineSeries
            HoverElement = [heCurrent]
            Brush.BackColor = clDefault
            Pointer.InflateMargins = True
            Pointer.Style = psRectangle
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Y'
            YValues.Order = loNone
          end
        end
        object Chart12: TChart
          Left = 463
          Top = 32
          Width = 442
          Height = 201
          Legend.CheckBoxes = True
          Title.Text.Strings = (
            'Segmented Hanning Wave')
          View3D = False
          TabOrder = 6
          DefaultCanvas = 'TGDIPlusCanvas'
          ColorPaletteIndex = 13
          object SegmentedQRSHanning: TLineSeries
            HoverElement = [heCurrent]
            Title = 'QRS'
            Brush.BackColor = clDefault
            Pointer.InflateMargins = True
            Pointer.Style = psRectangle
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Y'
            YValues.Order = loNone
          end
          object SegmentedPHanning: TLineSeries
            HoverElement = [heCurrent]
            Title = 'P'
            Brush.BackColor = clDefault
            Pointer.InflateMargins = True
            Pointer.Style = psRectangle
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Y'
            YValues.Order = loNone
          end
          object SegmentedTHanning: TLineSeries
            HoverElement = [heCurrent]
            Title = 'T'
            Brush.BackColor = clDefault
            Pointer.InflateMargins = True
            Pointer.Style = psRectangle
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Y'
            YValues.Order = loNone
          end
        end
        object Chart13: TChart
          Left = 463
          Top = 247
          Width = 442
          Height = 201
          Legend.CheckBoxes = True
          Title.Text.Strings = (
            'Segmented Rectangle Wave')
          View3D = False
          TabOrder = 7
          DefaultCanvas = 'TGDIPlusCanvas'
          ColorPaletteIndex = 13
          object SegmentedQRSRect: TLineSeries
            HoverElement = [heCurrent]
            Title = 'QRS'
            Brush.BackColor = clDefault
            Pointer.InflateMargins = True
            Pointer.Style = psRectangle
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Y'
            YValues.Order = loNone
          end
          object SegmentedTRect: TLineSeries
            HoverElement = [heCurrent]
            Title = 'T'
            Brush.BackColor = clDefault
            Pointer.InflateMargins = True
            Pointer.Style = psRectangle
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Y'
            YValues.Order = loNone
          end
          object SegmentedPRect: TLineSeries
            HoverElement = [heCurrent]
            Title = 'P'
            Brush.BackColor = clDefault
            Pointer.InflateMargins = True
            Pointer.Style = psRectangle
            XValues.Name = 'X'
            XValues.Order = loAscending
            YValues.Name = 'Y'
            YValues.Order = loNone
          end
        end
      end
    end
  end
  object OpenDialog1: TOpenDialog
    Left = 56
    Top = 840
  end
  object OpenDialog2: TOpenDialog
    Left = 24
    Top = 840
  end
end
