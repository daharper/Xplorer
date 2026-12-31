unit Models.Xplorer;

interface

uses
  System.Generics.Collections, Aptus.Xml;

type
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

implementation

{----------------------------------------------------------------------------------------------------------------------}
constructor TOrder.Create;
begin
  inherited Create;

  fDelivery := TDelivery.Create;
end;

{----------------------------------------------------------------------------------------------------------------------}
destructor TOrder.Destroy;
begin
  fDelivery.Free;

  inherited;
end;

{----------------------------------------------------------------------------------------------------------------------}
constructor TCustomer.Create;
begin
  inherited Create;

  fOrders := TObjectList<TOrder>.Create(true);
end;

{----------------------------------------------------------------------------------------------------------------------}
destructor TCustomer.Destroy;
begin
  fOrders.Free;

  inherited;
end;

{----------------------------------------------------------------------------------------------------------------------}
constructor TCustomers.Create;
begin
  inherited Create(true);
end;

end.
