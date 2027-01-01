unit Forms.Main;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, System.Generics.Collections,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  htmlcomp, htMarkdownPanel, Utils.HtRenderer, Utils.TreeViewLoader,
  Aptus.Core, Aptus.Collections.Core, Aptus.Xml, Models.Xplorer, Reports.Base, Reports.Standard, Reports.Code;

type
  TXmlFiles = (xfCustomers);

  TMainForm = class(TForm)
    pnlTop: TPanel;
    btnSummary: TButton;
    btnOutstanding: TButton;
    btnDeliveries: TButton;
    btnAllOrders: TButton;
    btnAllCustomers: TButton;
    sbMain: TStatusBar;
    tvXml: TTreeView;
    splLeft: TSplitter;
    btnRoundtrip: TButton;
    btnXCusts: TButton;
    btnXOrders: TButton;
    btnBuildXml: TButton;
    btnFluent: TButton;
    btnShowLoading: TButton;
    btnShowDynamic: TButton;
    btnShowFluent: TButton;
    btnShowXml: TButton;
    btnShowObject: TButton;
    hpResults: THtMarkdownPanel;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormShow(Sender: TObject);
    procedure ReportClick(Sender: TObject);
    procedure tvXmlChange(Sender: TObject; Node: TTreeNode);
  private
    fXml: IBvElement;
    fCustomers: TCustomers;
    fNodeElements: TDictionary<TTreeNode, IBvElement>;
    fRenderer: THtPanelRenderer;

    function LoadXml(const aFileName: string): boolean;
    function ShowError(const aMessage: string): boolean;
    function GetStatus: string;

    procedure SetStatus(const aValue: string);

    property Status: string read GetStatus write SetStatus;
  public
  end;

const
  { the xml file used for demonstrations }
  XmlFile= 'Customers.xml';

  { maps to the tag property of the report buttons }
  Reports: array of TReportClass = [
      TCustomersReport,
      TOrdersReport,
      TDeliveriesReport,
      TOutstandingReport,
      TSummaryReport,
      TCustomersXReport,
      TOrdersXReport,
      TRoundtripReport,
      TDynamicReport,
      TFluentReport,
      TLoadingCodeReport,
      TDynamicCodeReport,
      TFluentCodeReport,
      TObjectCodeReport,
      TXmlCodeReport
    ];

var
  MainForm: TMainForm;

implementation

{$R *.dfm}

uses
  System.IOUtils,
  Aptus.Conversions;

{ event handlers }

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.ReportClick(Sender: TObject);
begin
  if not Assigned(fCustomers) then exit;

  var id := TButton(Sender).Tag;

  fRenderer.BeginUpdate;
  try
    fRenderer.ClearDisplay;
    TReport.Show(Reports[id], fXml, fCustomers, fNodeElements, fRenderer);
  finally
    fRenderer.EndUpdate;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.tvXmlChange(Sender: TObject; Node: TTreeNode);
begin
  if not Assigned(Node) then exit;

  fRenderer.ClearDisplay;

  var elem: IBvElement;

  if fNodeElements.TryGetValue(Node, elem) then
    fRenderer.DisplayXml(elem.AsPrettyXml);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.FormShow(Sender: TObject);
begin
  fRenderer := THtPanelRenderer.Create(hpResults);

  fNodeElements := TDictionary<TTreeNode, IBvElement>.Create;

  if LoadXml(XmlFile) then
     TTreeViewLoader.Execute(fXml, tvXml, fNodeElements);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  fRenderer := nil;
  fNodeElements.Free;
  fCustomers.Free;
end;

{ private methods }

{----------------------------------------------------------------------------------------------------------------------}
function TMainForm.LoadXml(const aFileName: string): boolean;
begin
  var path := ExtractFilePath(ParamStr(0)) + aFilename;

  Status := 'Parsing ' + path;

  // load the xml
  var load := TXml.ParseFile(path);

  if load.IsErr then exit(ShowError(load.Error));

  fXml := load.Value;

  Status := 'Mapping to Customers';

  // map the xml to an object
  fCustomers := TXml.ToObject<TCustomers>(fXml);

  Status := 'Ready';

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TMainForm.ShowError(const aMessage: string): boolean;
begin
  Status := aMessage;
  Result := false;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TMainForm.GetStatus: string;
begin
  Result := sbMain.SimpleText;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.SetStatus(const aValue: string);
begin
  sbMain.SimpleText := aValue;
end;

end.
