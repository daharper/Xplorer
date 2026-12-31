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
    object btnSummary: TButton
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
      OnClick = btnSummaryClick
    end
    object btnOutstanding: TButton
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
      OnClick = btnOutstandingClick
    end
    object btnDeliveries: TButton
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
      OnClick = btnDeliveriesClick
    end
    object btnAllOrders: TButton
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
      OnClick = btnAllOrdersClick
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
      OnClick = btnAllCustomersClick
    end
    object btnRoundtrip: TButton
      AlignWithMargins = True
      Left = 570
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
      OnClick = btnRoundtripClick
      ExplicitLeft = 720
    end
    object btnXCusts: TButton
      AlignWithMargins = True
      Left = 408
      Top = 6
      Width = 75
      Height = 32
      Hint = 'All Customers by Xml'
      Margins.Top = 6
      Align = alLeft
      Caption = 'X Custs'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 6
      OnClick = btnXCustsClick
      ExplicitLeft = 489
      ExplicitTop = 3
    end
    object btnXOrders: TButton
      AlignWithMargins = True
      Left = 489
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
      OnClick = btnXOrdersClick
      ExplicitLeft = 804
    end
    object btnBuildXml: TButton
      AlignWithMargins = True
      Left = 651
      Top = 6
      Width = 75
      Height = 32
      Hint = 'Dynamically build XML'
      Margins.Top = 6
      Align = alLeft
      Caption = 'Build Xml'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 8
      OnClick = btnBuildXmlClick
      ExplicitLeft = 842
    end
    object btnFluent: TButton
      AlignWithMargins = True
      Left = 732
      Top = 6
      Width = 75
      Height = 32
      Hint = 'Fluently build XML'
      Margins.Top = 6
      Align = alLeft
      Caption = 'Build Xml 2'
      ParentShowHint = False
      ShowHint = True
      TabOrder = 9
      OnClick = btnFluentClick
      ExplicitLeft = 891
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
      '  font-family: Consolas, monospace;'
      '  font-size: 13px;'
      '  background: #182231;'
      '  color: #C5D9EE;'
      '  border-radius: 4px;'
      '}'
      ''
      'pre {'
      '  padding: 12px 16px;'
      '  margin: 10px 0;'
      '  border: 1px solid #29384C;'
      '  line-height: 1.5;'
      '}'
      ''
      'code {'
      '  padding: 2px 5px;'
      '  color: #8FC7FF;'
      '}'
      ''
      'pre code {'
      '  padding: 0;'
      '  border: none;'
      '  border-radius: 0;'
      '  background: #182231;'
      '  color: #C5D9EE;'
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
