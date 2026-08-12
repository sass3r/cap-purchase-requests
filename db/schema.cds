namespace learning.purchase;

using { cuid, managed, sap.common.CodeList, Currency } from '@sap/cds/common';

entity Requests: cuid, managed {
    title: String(100) @mandatory;
    requester : String(80);
    neededBy : Date;
    status : Association to Statuses default 'DRAFT';
    supplier : Association to Suppliers @mandatory;
    currency : Currency;
    totalAmount : Decimal(15,2);
    items :  Composition of many RequestItems on items.request = $self;
}

entity RequestItems : cuid {
    request : Association to Requests;
    material : Association to Materials @mandatory;
    quantity : Decimal(13,3) @assert.range: [0.001, 999999];
    unitPrice : Decimal(15,2);
    amount : Decimal(15,2);
}

entity Suppliers : cuid, managed {
    name : String(120) @mandatory;
    taxId : String(20);
    email : String(120);
    isActive : Boolean default true;
    requests : Association to many Requests on requests.supplier = $self;
}

entity Materials : cuid {
    code : String(20) @mandatory;
    name : localized String(120);
    unit : String(5);
    listPrice : Decimal(15,2);
    currency : Currency;
}

entity Statuses : CodeList {
    key code : String(10);
        criticality : Integer;
}


