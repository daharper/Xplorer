unit Reports.Standard;

interface

uses
  Reports.Base;

type
  TCustomersReport = class(TReportBase)
  public
    procedure Render; override;
  end;

  TOrdersReport = class(TReportBase)
  public
    procedure Render; override;
  end;

  TDeliveriesReport = class(TReportBase)
  public
    procedure Render; override;
  end;

  TOutstandingReport = class(TReportBase)
  public
    procedure Render; override;
  end;

  TSummaryReport = class(TReportBase)
  public
    procedure Render; override;
  end;

  TDynamicReport = class(TReportBase)
  public
    procedure Render; override;
  end;

  TFluentReport = class(TReportBase)
  public
    procedure Render; override;
  end;

  TRoundtripReport = class(TReportBase)
  public
    procedure Render; override;
  end;

  TCustomersXReport = class(TReportBase)
  public
    procedure Render; override;
  end;

  TOrdersXReport = class(TReportBase)
  public
    procedure Render; override;
  end;

implementation

uses
  System.SysUtils,
  Aptus.Core,
  Aptus.Conversions,
  Aptus.Xml;

{ TCustomersReport }

{----------------------------------------------------------------------------------------------------------------------}
procedure TCustomersReport.Render;
begin
  inherited;

  AddTitle('Customers');

  BeginTable(['Id', 'Customer Name']);

  for var customer in Customers do
    AddRow([IntToStr(customer.Id), customer.Name]);

  EndTable;

  AddText(Format('%d customers found.', [Customers.Count]));
end;

{ TOrdersReport }

{----------------------------------------------------------------------------------------------------------------------}
procedure TOrdersReport.Render;
begin
  inherited;

  var count := 0;

  AddTitle('Orders');

  BeginTable(['Id', 'Status', 'Total']);

  for var customer in Customers do
  begin
    for var order in customer.Orders do
    begin
      AddRow([IntToStr(order.Id), order.Status, TConvert.MoneyToStr(order.Total).Value]);
      Inc(count);
    end;
  end;

  EndTable;

  AddText(Format('%d orders found.', [count]));
end;

{ TDeliveriesReport }

{----------------------------------------------------------------------------------------------------------------------}
procedure TDeliveriesReport.Render;
begin
  inherited;

  var count := 0;

  AddTitle('Deliveries');

  BeginTable(['Order Id', 'Method', 'Date']);

  for var customer in Customers do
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

  AddText(Format('%d deliveries found.', [count]));
end;

{ TOutstandingReport }

{----------------------------------------------------------------------------------------------------------------------}
procedure TOutstandingReport.Render;
begin
  inherited;

  var count := 0;

  AddTitle('Outstanding Orders');

  BeginTable(['Id', 'Status', 'Total']);

  for var customer in Customers do
  begin
    for var order in customer.Orders do
    begin
      if order.Status <> 'outstanding' then continue;

      AddRow([IntToStr(order.Id), order.Status, TConvert.MoneyToStr(order.Total).Value]);
      Inc(count);
    end;
  end;

  EndTable;

  AddText(Format('%d outstanding orders found.', [count]));
end;

{ TSummaryReport }

{----------------------------------------------------------------------------------------------------------------------}
procedure TSummaryReport.Render;
begin
  inherited;

  var grandTotal: Currency := 0;
  var grandOutstanding: Currency := 0;
  var orderCount := 0;

  AddTitle('Customer Summary');

  BeginTable(['Id', 'Customer Name', 'Orders', 'Total', 'Outstanding']);

  for var customer in Customers do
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

  AddText(Format('%d customers, %d orders.', [Customers.Count, orderCount]));
end;

{ TDynamicReport }

{----------------------------------------------------------------------------------------------------------------------}
procedure TDynamicReport.Render;
begin
  inherited;

  var car := TXml.New('car');

  car.year := 2022;
  car.reg := 'AB12 CDE';

  car.specs['make'] := 'Toyota';
  car.specs['model'] := 'Corolla';

  AddTitle('Dynamic XML Construction');
  AddText('Shows the output of using dynamic interception to build an XML object.');

  AddXml(car.AsPrettyXml);
end;

{ TFluentReport }

{----------------------------------------------------------------------------------------------------------------------}
procedure TFluentReport.Render;
begin
  inherited;

  var car: IBvElement := TBvElement.Create('car');

  car.Push('year', '2022')
     .Push('reg', 'AB12 CDE')
     .E('specs')
        .A('make', 'Toyota')
        .A('model', 'Corolla');

  AddTitle('Fluent XML Construction');
  AddText('Shows the output of using the fluent API to build an XML object.');

  AddXml(car.AsPrettyXml);
end;

{ TRoundtripReport }

{----------------------------------------------------------------------------------------------------------------------}
procedure TRoundtripReport.Render;
begin
  inherited;

  var xml := TXml.ToXml(Customers, 'Customers');

  AddTitle('XML Round Trip');
  AddText('Roundtripping the XML to an from an Object.');

  AddText(Format('%d customers mapped.', [Customers.Count]));

  AddXml(xml.AsPrettyXml);
end;

{ TCustomersXReport }

{----------------------------------------------------------------------------------------------------------------------}
procedure TCustomersXReport.Render;
begin
  inherited;

  var customers := Xml.FindElems('Customer');

  AddTitle('XML Customers');
  AddText('Demonstrates creating the customers report using the XML objects directly.');

  BeginTable(['Id', 'Customer Name']);

  for var customer in Customers do
    AddRow([customer.AsStr('id').OrElse(''), customer.AsStr('name').OrElse('')]);

  EndTable;

  AddText(Format('%d customers found.', [customers.Count]));
end;

{ TOrdersXReport }

{----------------------------------------------------------------------------------------------------------------------}
procedure TOrdersXReport.Render;
begin
  inherited;

  var orders := Xml.FindPaths(['Customer', 'Orders', 'Order']);

  AddTitle('XML Orders');
  AddText('Demonstrates creating the orders report using the XML objects directly.');

  BeginTable(['Id', 'Status', 'Total']);

  for var order in orders do
    AddRow([
      order.AsStr('id').OrElse(''),
      order.AsStr('status').OrElse(''),
      TConvert.MoneyToStr(order.AsMoney('total').Value).Value
    ]);

  EndTable;

  AddText(Format('%d orders found.', [orders.Count]));
end;

end.
