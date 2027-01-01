unit Reports.Code;

interface

uses
  Reports.Base;

type
  TLoadingCodeReport = class(TReportBase)
    procedure Render; override;
  end;

  TDynamicCodeReport = class(TReportBase)
    procedure Render; override;
  end;

  TFluentCodeReport = class(TReportBase)
    procedure Render; override;
  end;

  TObjectCodeReport = class(TReportBase)
    procedure Render; override;
  end;

  TXmlCodeReport = class(TReportBase)
    procedure Render; override;
  end;

implementation

{ TLoadingCodeReport }

procedure TLoadingCodeReport.Render;
const
  Code_1 =  '''
            var load := TXml.ParseFile(path);

            if load.IsErr then
              exit(ShowError(load.Error));

            fXml := load.Value;

            fCustomers := TXml.ToObject<TCustomers>(fXml);
            ''';

  Code_2 =  '''
            TDelivery = class
            private
              fMethod: string;
              fDate: string;
            public
              property method: string read fMethod write fMethod;
              property date: string read fDate write fDate;
            end;

            [Xml('Order')]
            TOrder = class
            private
              fId: integer;
              fStatus: string;
              fTotal: Currency;
              fDelivery: TDelivery;
            public
              constructor Create;
              destructor Destroy; override;

              [Xml('id', xsAttributes)]
              property Id: integer read fId write fId;

              [Xml('status', xsAttributes)]
              property Status: string read fStatus write fStatus;

              [Xml('total', xsAttributes)]
              property Total: Currency read fTotal write fTotal;

              property Delivery: TDelivery read fDelivery;
            end;

            TCustomer = class
            private
              fId: integer;
              fName: string;
              fOrders: TObjectList<TOrder>;
            public
              constructor Create;
              destructor Destroy; override;

              property id: integer read fId write fId;
              property name: string read fName write fName;
              property Orders: TObjectList<TOrder> read fOrders;
            end;

            TCustomers = class(TObjectList<TCustomer>)
            public
              constructor Create; reintroduce;
            end;
            ''';
begin
  inherited;

  AddTitle('XML to Object Example');

  AddText('This is an example of loading, parsing, and mapping an XML to an object.');
  AddDelphi(Code_1);

  AddTitle('Mapping an Object');
  AddText('The XML mapper uses conventions to map XML to Delphi objects automatically.');
  AddText('Attributes can be used to customise the mapping.');

  AddDelphi(Code_2);
end;

{ TDynamicCodeReport }

procedure TDynamicCodeReport.Render;
const
  Code =  '''
          var car := TXml.New('car');

          car.year := 2022;
          car.reg := 'AB12 CDE';

          car.specs['make'] := 'Toyota';
          car.specs['model'] := 'Corolla';
          ''';
begin
  inherited;

  AddTitle('Dynamic Construction');
  AddText('This is an example of constructing XML dynamically.');
  AddDelphi(Code);
end;

{ TFluentCodeReport }

procedure TFluentCodeReport.Render;
const
  Code =  '''
          var car: IBvElement := TBvElement.Create('car');

          car.Push('year', '2022')
             .Push('reg', 'AB12 CDE')
             .E('specs')
                .A('make', 'Toyota')
                .A('model', 'Corolla');

          var xml = car.AsPrettyXml;
          ''';
begin
  inherited;

  AddTitle('Fluent Constuction');
  AddText('This is an example of constructing XML fluently.');
  AddDelphi(Code);
end;

{ TObjectCodeReport }

procedure TObjectCodeReport.Render;
const
  Code =  '''
          for var customer in fCustomers do
          begin
            for var order in customer.Orders do
            begin
              AddRow([
                IntToStr(order.Id),
                order.Status,
                TConvert.MoneyToStr(order.Total).Value
              ]);

              Inc(count);
            end;
          end;
          ''';
begin
  inherited;

  AddTitle('Mapped Objects');
  AddText('An example of using the mapped object.');

  AddDelphi(Code);
end;

{ TXmlCodeReport }

procedure TXmlCodeReport.Render;
const
  Code =  '''
          var customers := Xml.FindElems('Customer');

          for var customer in Customers do
          begin
            AddRow([
              customer.AsStr('id').OrElse(''),
              customer.AsStr('name').OrElse('')
            ]);
          end;
          ''';
begin
  inherited;

  AddTitle('Xml Object');
  AddText('Instead of using a mapped object, the XML object itself can be used.');

  AddDelphi(Code);
end;

end.
