unit Forms.Main;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, System.Generics.Collections,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, htmlcomp,
  htMarkdownPanel, Aptus.Core, Aptus.Collections.Core, Aptus.Xml, Models.Xplorer;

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
    hpResults: THtMarkdownPanel;
    btnRoundtrip: TButton;
    btnXCusts: TButton;
    btnXOrders: TButton;
    btnBuildXml: TButton;
    btnFluent: TButton;
    procedure btnAllCustomersClick(Sender: TObject);
    procedure btnAllOrdersClick(Sender: TObject);
    procedure btnBuildXmlClick(Sender: TObject);
    procedure btnDeliveriesClick(Sender: TObject);
    procedure btnFluentClick(Sender: TObject);
    procedure btnOutstandingClick(Sender: TObject);
    procedure btnRoundtripClick(Sender: TObject);
    procedure btnSummaryClick(Sender: TObject);
    procedure btnXCustsClick(Sender: TObject);
    procedure btnXOrdersClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormShow(Sender: TObject);
    procedure tvXmlChange(Sender: TObject; Node: TTreeNode);
  private
    fXml: IBvElement;
    fCustomers: TCustomers;
    fNodeElements: TDictionary<TTreeNode, IBvElement>;

    function LoadXml(const aType: TXmlFiles): boolean;
    function ShowError(const aMessage: string): boolean;
    function GetStatus: string;

    procedure SetStatus(const aValue: string);
    procedure LoadTreeView;
    procedure DisplayXml(const aXml: string);
    procedure DisplayTitle(const aText: string);
    procedure DisplayText(const aText: string);
    procedure ClearDisplay;
    procedure StartTable(const aHeadings: array of string);
    procedure AddRow(const aColumns: array of string);
    procedure EndTable;

    property Status: string read GetStatus write SetStatus;
  public
    { Public declarations }
  end;

const
  XmlFiles: array [TXmlFiles] of string = ('Customers.xml');

var
  MainForm: TMainForm;

implementation

{$R *.dfm}

uses
  System.IOUtils,
  Aptus.Conversions;

{ event handlers }

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.btnAllCustomersClick(Sender: TObject);
begin
  if not Assigned(fCustomers) then exit;

  hpResults.HTML.BeginUpdate;

  try
    ClearDisplay;

    DisplayTitle('Customers');
    StartTable(['Id', 'Customer Name']);

    for var customer in fCustomers do
      AddRow([IntToStr(customer.Id), customer.Name]);

    EndTable;

    DisplayText(Format('%d customers found.', [fCustomers.Count]));
  finally
    hpResults.HTML.EndUpdate;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.btnAllOrdersClick(Sender: TObject);
begin
  if not Assigned(fCustomers) then exit;

  var count := 0;

  hpResults.HTML.BeginUpdate;

  try
    ClearDisplay;

    DisplayTitle('Orders');
    StartTable(['Id', 'Status', 'Total']);

    for var customer in fCustomers do
    begin
      for var order in customer.Orders do
      begin
        AddRow([IntToStr(order.Id), order.Status, TConvert.MoneyToStr(order.Total).Value]);
        Inc(count);
      end;
    end;

    EndTable;

    DisplayText(Format('%d orders found.', [count]));
  finally
    hpResults.HTML.EndUpdate;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.btnDeliveriesClick(Sender: TObject);
begin
  if not Assigned(fCustomers) then exit;

  var count := 0;

  hpResults.HTML.BeginUpdate;

  try
    ClearDisplay;

    DisplayTitle('Deliveries');
    StartTable(['Order Id', 'Method', 'Date']);

    for var customer in fCustomers do
    begin
      for var order in customer.Orders do
      begin
        var delivery := order.Delivery;

        if not Assigned(delivery) then continue;

        if (delivery.Method = '') and
           (delivery.Date = '') then continue;

        AddRow([IntToStr(order.Id), delivery.Method, delivery.Date]);
        Inc(count);
      end;
    end;

    EndTable;

    DisplayText(Format('%d deliveries found.', [count]));
  finally
    hpResults.HTML.EndUpdate;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.btnOutstandingClick(Sender: TObject);
begin
  if not Assigned(fCustomers) then exit;

  var count := 0;

  hpResults.HTML.BeginUpdate;

  try
    ClearDisplay;

    DisplayTitle('Outstanding Orders');
    StartTable(['Id', 'Status', 'Total']);

    for var customer in fCustomers do
    begin
      for var order in customer.Orders do
      begin
        if order.Status <> 'outstanding' then continue;

        AddRow([IntToStr(order.Id), order.Status, TConvert.MoneyToStr(order.Total).Value]);
        Inc(count);
      end;
    end;

    EndTable;

    DisplayText(Format('%d outstanding orders found.', [count]));
  finally
    hpResults.HTML.EndUpdate;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.btnSummaryClick(Sender: TObject);
begin
  if not Assigned(fCustomers) then exit;

  var grandTotal: Currency := 0;
  var grandOutstanding: Currency := 0;
  var orderCount := 0;

  hpResults.HTML.BeginUpdate;

  try
    ClearDisplay;

    DisplayTitle('Customer Summary');
    StartTable(['Id', 'Customer Name', 'Orders', 'Total', 'Outstanding']);

    for var customer in fCustomers do
    begin
      var total: Currency := 0;
      var outstanding: Currency := 0;

      for var order in customer.Orders do
      begin
        total := total + order.Total;

        if order.Status = 'outstanding' then
          outstanding := outstanding + order.Total;
      end;

      AddRow([
        IntToStr(customer.Id),
        customer.Name,
        IntToStr(customer.Orders.Count),
        TConvert.MoneyToStr(total).Value,
        TConvert.MoneyToStr(outstanding).Value
      ]);

      Inc(orderCount, customer.Orders.Count);

      grandTotal := grandTotal + total;
      grandOutstanding := grandOutstanding + outstanding;
    end;

    AddRow([
      '',
      'Total',
      IntToStr(orderCount),
      TConvert.MoneyToStr(grandTotal).Value,
      TConvert.MoneyToStr(grandOutstanding).Value
    ]);

    EndTable;

    DisplayText(Format('%d customers, %d orders.',
      [fCustomers.Count, orderCount]));
  finally
    hpResults.HTML.EndUpdate;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.tvXmlChange(Sender: TObject; Node: TTreeNode);
begin
  if not Assigned(Node) then exit;

  ClearDisplay;

  var elem: IBvElement;

  if fNodeElements.TryGetValue(Node, elem) then
    DisplayXml(elem.AsPrettyXml);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.FormShow(Sender: TObject);
begin
  fNodeElements := TDictionary<TTreeNode, IBvElement>.Create;

  if LoadXml(xfCustomers) then LoadTreeView;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  fNodeElements.Free;
  fCustomers.Free;
end;

{ private methods }

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.ClearDisplay;
begin
  hpResults.HTML.Clear;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.DisplayTitle(const aText: string);
begin
  var text := '<h2>' + aText + '</h2>';

  hpResults.HTML.Add(text);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.DisplayText(const aText: string);
begin
  var text := '<p>' + aText + '</p>';

  hpResults.HTML.Add(text);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.StartTable(const aHeadings: array of string);
begin
  hpResults.HTML.Add('<table>');
  hpResults.HTML.Add('<thead>');
  hpResults.HTML.Add('<tr>');

  for var heading in aHeadings do
    hpResults.HTML.Add('<th>' + heading + '</th>');

  hpResults.HTML.Add('</tr>');
  hpResults.HTML.Add('</thead>');
  hpResults.HTML.Add('<tbody>');
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.AddRow(const aColumns: array of string);
begin
  var text := '<tr>';

  for var column in aColumns do
    text := text + '<td>' + TXml.EscapeText(column) + '</td>';

  text := text + '</tr>';

  hpResults.HTML.Add(text);
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.btnBuildXmlClick(Sender: TObject);
begin
  var car := TXml.New('car');

  car.year := 2022;
  car.reg := 'AB12 CDE';

  car.specs['make'] := 'Toyota';
  car.specs['model'] := 'Corolla';

  hpResults.HTML.BeginUpdate;

  try
    ClearDisplay;

    DisplayTitle('Dynamic XML Construction');
    DisplayXml(car.AsPrettyXml);
  finally
    hpResults.HTML.EndUpdate;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.btnFluentClick(Sender: TObject);
begin
  var car: IBvElement := TBvElement.Create('car');

  car.Push('year', '2022')
     .Push('reg', 'AB12 CDE')
     .E('specs')
        .A('make', 'Toyota')
        .A('model', 'Corolla');

  hpResults.HTML.BeginUpdate;

  try
    ClearDisplay;

    DisplayTitle('Fluent XML Construction');
    DisplayXml(car.AsPrettyXml);
  finally
    hpResults.HTML.EndUpdate;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.btnRoundtripClick(Sender: TObject);
begin
  if not Assigned(fCustomers) then exit;

  var xml := TXml.ToXml(fCustomers, 'Customers');

  hpResults.HTML.BeginUpdate;

  try
    ClearDisplay;

    DisplayTitle('XML Round Trip');
    DisplayText(Format('%d customers mapped.', [fCustomers.Count]));

    DisplayXml(xml.AsPrettyXml);
  finally
    hpResults.HTML.EndUpdate;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.btnXCustsClick(Sender: TObject);
begin
  if not Assigned(fXml) then exit;

  var customers := fXml.FindElems('Customer');

  hpResults.HTML.BeginUpdate;

  try
    ClearDisplay;

    DisplayTitle('XML Customers');
    StartTable(['Id', 'Customer Name']);

    for var customer in customers do
      AddRow([customer.AsStr('id').OrElse(''), customer.AsStr('name').OrElse('')]);

    EndTable;

    DisplayText(Format('%d customers found.', [customers.Count]));
  finally
    hpResults.HTML.EndUpdate;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.btnXOrdersClick(Sender: TObject);
begin
  if not Assigned(fXml) then exit;

  var orders := fXml.FindPaths(['Customer', 'Orders', 'Order']);

  hpResults.HTML.BeginUpdate;

  try
    ClearDisplay;

    DisplayTitle('XML Orders');
    StartTable(['Id', 'Status', 'Total']);

    for var order in orders do
      AddRow([order.AsStr('id').OrElse(''),
        order.AsStr('status').OrElse(''),
        TConvert.MoneyToStr(order.AsMoney('total').Value).Value
      ]);

    EndTable;

    DisplayText(Format('%d orders found.', [orders.Count]));
  finally
    hpResults.HTML.EndUpdate;
  end;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.EndTable;
begin
  hpResults.HTML.Add('</tbody>');
  hpResults.HTML.Add('</table>');
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.DisplayXml(const aXml: string);
begin
  // HCL renders CRLF as two line breaks within preformatted content.
  var xml := StringReplace(aXml, #13#10, #10, [rfReplaceAll]);

  var html := '<pre><code class="language-xml">' +
    TXml.EscapeText(xml) + '</code></pre><br>';

  hpResults.HTML.Add(html);
end;

{----------------------------------------------------------------------------------------------------------------------}
function TMainForm.LoadXml(const aType: TXmlFiles): boolean;
begin
  var path := ExtractFilePath(ParamStr(0)) + XmlFiles[aType];

  Status := 'Parsing ' + path;
  var load := TXml.ParseFile(path);

  if load.IsErr then exit(ShowError(load.Error));

  fXml := load.Value;

  Status := 'Mapping to Customers';

  fCustomers := TXml.ToObject<TCustomers>(fXml);

  Status := 'Ready';

  Result := true;
end;

{----------------------------------------------------------------------------------------------------------------------}
procedure TMainForm.LoadTreeView;

  procedure AddElement(const aParent: TTreeNode; const aElem: IBvElement);
  begin
    var caption := aElem.Name;

    if (aElem.ElemCount = 0) and (aElem.Value <> '') then
      caption := caption + ': ' + aElem.Value;

    var node := tvXml.Items.AddChild(aParent, caption);

    fNodeElements.Add(node, aElem);

    for var i := 0 to aElem.AttrCount - 1 do
    begin
      var attr  := aElem.AttrAt(i);
      var child := tvXml.Items.AddChild(node, Format('@%s = "%s"', [attr.Name, attr.Value]));

      fNodeElements.Add(child, aElem);
    end;

    for var child in aElem.Elems do
      AddElement(node, child);
  end;

begin
  tvXml.Items.BeginUpdate;

  try
    fNodeElements.Clear;
    tvXml.Items.Clear;

    if Assigned(fXml) then
    begin
      AddElement(nil, fXml);
      tvXml.FullExpand;
    end;
  finally
    tvXml.Items.EndUpdate;
  end;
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
