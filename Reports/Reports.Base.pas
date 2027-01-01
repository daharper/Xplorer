unit Reports.Base;

interface

uses
  System.Generics.Collections,
  Vcl.ComCtrls,
  Utils.HtRenderer,
  Utils.TreeViewLoader,
  Aptus.Xml,
  Models.Xplorer;

type
  /// <summary>
  ///  Provides a base class for producing reports.
  /// </summary>
  TReportBase = class
  private
    fXml: IBvElement;
    fCustomers: TCustomers;
    fNodeElements: TDictionary<TTreeNode, IBvElement>;
    fHtRenderer: THtPanelRenderer;

    function GetElement(aNode: TTreeNode): IBvElement; inline;
  protected
    property Customers: TCustomers read fCustomers;
    property Element[aNode: TTreeNode]: IBvElement read GetElement;
    property Xml: IBvElement read fXml;

    procedure BeginReport; virtual;
    procedure EndReport; virtual;

    procedure Clear;

    procedure AddXml(const aXml: string);
    procedure AddDelphi(const aCode: string);
    procedure AddTitle(const aText: string);
    procedure AddText(const aText: string);
    procedure AddBreak;

    procedure BeginTable(const aHeadings: array of string);
    procedure AddRow(const aColumns: array of string);
    procedure EndTable;
  public
    constructor Create(
      const aXml: IBvElement;
      const aCustomers: TCustomers;
      const aNodeElements: TDictionary<TTreeNode, IBvElement>;
      const aHtRenderer: THtPanelRenderer);

    procedure Render; virtual; abstract;
  end;

  TReportClass = class of TReportBase;

  /// <summary>
  ///  Creates the specified report and calls its render methods.
  /// </summmary>
  TReport = class
  public
    class procedure Show(
      const aReport: TReportClass;
      const aXml: IBvElement;
      const aCustomers: TCustomers;
      const aNodeElements: TDictionary<TTreeNode, IBvElement>;
      const aHtRenderer: THtPanelRenderer);
  end;

implementation

uses
  Aptus.Core;

{ TReportBase }

{----------------------------------------------------------------------------------------------------------------------}
constructor TReportBase.Create(
  const aXml: IBvElement;
  const aCustomers: TCustomers;
  const aNodeElements: TDictionary<TTreeNode, IBvElement>;
  const aHtRenderer: THtPanelRenderer);
begin
  fXml          := aXml;
  fCustomers    := aCustomers;
  fNodeElements := aNodeElements;
  fHtRenderer   := aHtRenderer;
end;

{----------------------------------------------------------------------------------------------------------------------}
function TReportBase.GetElement(aNode: TTreeNode): IBvElement;
begin
  Result := fNodeElements[aNode];
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TReportBase.BeginReport;
begin
  fHtRenderer.BeginUpdate;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TReportBase.EndReport;
begin
  fHtRenderer.EndUpdate;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TReportBase.Clear;
begin
  fHtRenderer.ClearDisplay;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TReportBase.AddBreak;
begin
  fHtRenderer.DisplayBreak;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TReportBase.AddDelphi(const aCode: string);
begin
  fHtRenderer.DisplayDelphi(aCode);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TReportBase.AddText(const aText: string);
begin
  fHtRenderer.DisplayText(aText);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TReportBase.AddTitle(const aText: string);
begin
  fHtRenderer.DisplayTitle(aText);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TReportBase.AddXml(const aXml: string);
begin
  fHtRenderer.DisplayXml(aXml);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TReportBase.BeginTable(const aHeadings: array of string);
begin
  fHtRenderer.StartTable(aHeadings);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TReportBase.AddRow(const aColumns: array of string);
begin
  fHtRenderer.AddRow(aColumns);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TReportBase.EndTable;
begin
  fHtRenderer.EndTable;
end;

{ TReport }

{----------------------------------------------------------------------------------------------------------------------}
class procedure TReport.Show(
  const aReport: TReportClass;
  const aXml: IBvElement;
  const aCustomers: TCustomers;
  const aNodeElements: TDictionary<TTreeNode, IBvElement>;
  const aHtRenderer: THtPanelRenderer);
var
  scope: TScope;
begin
  var report := scope.Owns(aReport.Create(aXml, aCustomers, aNodeElements, aHtRenderer));

  report.Render;
end;

end.
