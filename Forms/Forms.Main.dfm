object MainForm: TMainForm
  Left = 0
  Top = 0
  Caption = 'Xplorer'
  ClientHeight = 838
  ClientWidth = 1275
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poMainFormCenter
  OnClose = FormClose
  OnShow = FormShow
  TextHeight = 15
  object splLeft: TSplitter
    Left = 489
    Top = 41
    Width = 4
    Height = 778
    ExplicitLeft = 585
    ExplicitHeight = 877
  end
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 1275
    Height = 41
    Align = alTop
    BevelOuter = bvNone
    Caption = 'pnlTop'
    ShowCaption = False
    TabOrder = 1
    ExplicitTop = -6
    object btnSummary: TButton
      Tag = 4
      AlignWithMargins = True
      Left = 327
      Top = 6
      Width = 75
      Height = 32
      Hint = 'Order Summary'
      Margins.Top = 6
      Align = alLeft
      Caption = 'Summary'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 4
      OnClick = ReportClick
    end
    object btnOutstanding: TButton
      Tag = 3
      AlignWithMargins = True
      Left = 246
      Top = 6
      Width = 75
      Height = 32
      Hint = 'Outstanding orders'
      Margins.Top = 6
      Align = alLeft
      Caption = 'Outstanding'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 3
      OnClick = ReportClick
    end
    object btnDeliveries: TButton
      Tag = 2
      AlignWithMargins = True
      Left = 165
      Top = 6
      Width = 75
      Height = 32
      Hint = 'Orders with delivery information'
      Margins.Top = 6
      Align = alLeft
      Caption = 'Deliveries'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 2
      OnClick = ReportClick
    end
    object btnAllOrders: TButton
      Tag = 1
      AlignWithMargins = True
      Left = 84
      Top = 6
      Width = 75
      Height = 32
      Hint = 'All Orders'
      Margins.Top = 6
      Align = alLeft
      Caption = 'Orders'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 1
      OnClick = ReportClick
    end
    object btnAllCustomers: TButton
      AlignWithMargins = True
      Left = 3
      Top = 6
      Width = 75
      Height = 32
      Hint = 'All Customers'
      Margins.Top = 6
      Align = alLeft
      Caption = 'Customers'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 0
      OnClick = ReportClick
    end
    object btnRoundtrip: TButton
      Tag = 7
      AlignWithMargins = True
      Left = 599
      Top = 6
      Width = 75
      Height = 32
      Hint = 'Roundtrip Xml'
      Margins.Top = 6
      Align = alLeft
      Caption = 'Roundtrip'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 5
      OnClick = ReportClick
      ExplicitLeft = 570
    end
    object btnXCusts: TButton
      Tag = 5
      AlignWithMargins = True
      Left = 437
      Top = 6
      Width = 75
      Height = 32
      Hint = 'All Customers by Xml'
      Margins.Left = 32
      Margins.Top = 6
      Align = alLeft
      Caption = 'X Custs'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 6
      OnClick = ReportClick
      ExplicitLeft = 408
    end
    object btnXOrders: TButton
      Tag = 6
      AlignWithMargins = True
      Left = 518
      Top = 6
      Width = 75
      Height = 32
      Hint = 'All Orders by Xml'
      Margins.Top = 6
      Align = alLeft
      Caption = 'X Orders'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 7
      OnClick = ReportClick
      ExplicitLeft = 489
    end
    object btnBuildXml: TButton
      Tag = 8
      AlignWithMargins = True
      Left = 680
      Top = 6
      Width = 75
      Height = 32
      Hint = 'Dynamically build XML'
      Margins.Top = 6
      Align = alLeft
      Caption = 'Dynamic'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 8
      OnClick = ReportClick
      ExplicitLeft = 651
    end
    object btnFluent: TButton
      Tag = 9
      AlignWithMargins = True
      Left = 761
      Top = 6
      Width = 75
      Height = 32
      Hint = 'Fluently build XML'
      Margins.Top = 6
      Align = alLeft
      Caption = 'Fluent'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 9
      OnClick = ReportClick
      ExplicitLeft = 732
    end
    object btnShowLoading: TButton
      Tag = 10
      AlignWithMargins = True
      Left = 871
      Top = 6
      Width = 75
      Height = 32
      Hint = 'Shows the loading and mapping code'
      Margins.Left = 32
      Margins.Top = 6
      Align = alLeft
      Caption = 'Loading'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 10
      OnClick = ReportClick
      ExplicitLeft = 916
    end
    object btnShowDynamic: TButton
      Tag = 11
      AlignWithMargins = True
      Left = 952
      Top = 6
      Width = 75
      Height = 32
      Hint = 'Shows dynamic xml construction'
      Margins.Top = 6
      Align = alLeft
      Caption = 'Dynamic'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 11
      OnClick = ReportClick
      ExplicitLeft = 996
    end
    object btnShowFluent: TButton
      Tag = 12
      AlignWithMargins = True
      Left = 1033
      Top = 6
      Width = 75
      Height = 32
      Hint = 'Shows code to fluently build a document'
      Margins.Top = 6
      Align = alLeft
      Caption = 'Fluent'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 12
      OnClick = ReportClick
      ExplicitLeft = 1084
    end
    object btnShowXml: TButton
      Tag = 14
      AlignWithMargins = True
      Left = 1195
      Top = 6
      Width = 75
      Height = 32
      Hint = 'Shows code manipulating the xml document'
      Margins.Top = 6
      Align = alLeft
      Caption = 'Xml'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 13
      OnClick = ReportClick
      ExplicitLeft = 1111
    end
    object btnShowObject: TButton
      Tag = 13
      AlignWithMargins = True
      Left = 1114
      Top = 6
      Width = 75
      Height = 32
      Hint = 'Shows code manipulating the object graph'
      Margins.Top = 6
      Align = alLeft
      Caption = 'Object'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 14
      OnClick = ReportClick
      ExplicitLeft = 1111
    end
  end
  object sbMain: TStatusBar
    Left = 0
    Top = 819
    Width = 1275
    Height = 19
    Panels = <>
    SimplePanel = True
  end
  object tvXml: TTreeView
    Left = 0
    Top = 41
    Width = 489
    Height = 778
    Align = alLeft
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 15653317
    Font.Height = -16
    Font.Name = 'Segoe UI'
    Font.Style = []
    Indent = 19
    ParentFont = False
    ReadOnly = True
    TabOrder = 0
    StyleElements = [seClient, seBorder]
    OnChange = tvXmlChange
  end
  object hpResults: THtMarkdownPanel
    Left = 493
    Top = 41
    Width = 782
    Height = 778
    Align = alClient
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clLightsteelblue
    Font.Height = 14
    Font.Name = 'JetBrains Mono'
    Font.Style = []
    ParentFont = False
    ParentShowHint = False
    ShowHint = True
    TabOrder = 3
    Touch.InteractiveGestures = [igZoom, igPan, igPressAndTap]
    Touch.InteractiveGestureOptions = [igoPanSingleFingerHorizontal, igoPanSingleFingerVertical, igoPanInertia]
    Touch.ParentTabletOptions = False
    Touch.TabletOptions = [toPressAndHold, toSmoothScrolling]
    StyleName = 'Windows11 Impressive Dark SE'
    Styles.Strings = (
      'body {'
      '  background: #0F1319;'
      '  color: #D4DCE7;'
      '  font-family: '#39'Segoe UI'#39', sans-serif;'
      '  font-size: 14px;'
      '  padding: 12px 16px;'
      '  line-height: 1.5;'
      '}'
      ''
      'h1, h2, h3, h4, h5, h6 {'
      '  color: #FFAB62;'
      '  font-weight: 600;'
      '  margin: 16px 0 8px 0;'
      '}'
      ''
      'h1 { font-size: 24px; }'
      'h2 { font-size: 20px; }'
      'h3 { font-size: 16px; }'
      ''
      'p {'
      '  margin: 8px 0;'
      '}'
      ''
      'pre, code {'
      '    font-family: Consolas, monospace;'
      '    font-size: 12pt;'
      '    background: #F5EFDC;'
      '    color: #344054;'
      '    border-radius: 4px;'
      '}'
      ''
      'pre {'
      '    padding: 12px 16px;'
      '    margin: 10px 0;'
      '    border: 1px solid #D8CDB2;'
      '    line-height: 1.5;'
      '}'
      ''
      'code {'
      '    padding: 2px 5px;'
      '    color: #315D87;'
      '}'
      ''
      'pre code {'
      '    padding: 0;'
      '    border: none;'
      '    border-radius: 0;'
      '    background: #F5EFDC;'
      '    color: #344054;'
      '}'
      ''
      'blockquote {'
      '  background: #151E2B;'
      '  border-left: 3px solid #6485B8;'
      '  color: #A5B5CA;'
      '  padding: 8px 12px;'
      '  margin: 12px 0;'
      '}'
      ''
      'a {'
      '  color: #79B8FF;'
      '  text-decoration: none;'
      '}'
      ''
      'a:hover {'
      '  text-decoration: underline;'
      '}'
      ''
      'img {'
      '  max-width: 90%;'
      '}'
      ''
      'table {'
      '  border-collapse: collapse;'
      '  margin: 16px 0;'
      '  font-size: 13px;'
      '}'
      ''
      'th, td {'
      '  border: 1px solid #2B394D;'
      '  padding: 8px 12px;'
      '}'
      ''
      'th {'
      '  background: #202D40;'
      '  color: #8FC7FF;'
      '  font-weight: 600;'
      '  text-align: left;'
      '}'
      ''
      'td {'
      '  background: #151E2B;'
      '  color: #D4DCE7;'
      '}'
      ''
      'tbody tr td:first-child {'
      '  color: #FFAB62;'
      '}'
      ''
      'strong {'
      '  color: #8FC7FF;'
      '  font-weight: 600;'
      '}'
      ''
      'em {'
      '  color: #A5B5CA;'
      '}'
      ''
      'hr {'
      '  border: none;'
      '  border-top: 1px solid #29384C;'
      '  margin: 16px 0;'
      '}')
    TouchScroll = False
    VerticalScrollBar = hsbAuto
    HighlightTextColor = 0
    EnableSelection = True
    ScaleMin = 10.000000000000000000
    ScaleMax = 1000.000000000000000000
  end
end
