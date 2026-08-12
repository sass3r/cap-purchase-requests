using { learning.purchase as db } from '../db/schema';
using { northbreeze as remote } from './external/northbreeze';

@(requires: 'authenticated-user')
service PurchaseService @(path: '/purchase', impl: './purchase-service.js') {
    @(restrict: [
        { grant: ['READ', 'approve', 'reject'], to: 'Approver'},
        { grant: ['*', 'submit'], to: 'Requester', where: 'createdBy = $user' },
        { grant: '*', to: 'Admin'}
    ])
    entity Requests as projection on db.Requests
        excluding { modifiedBy }
        actions {
            @(requires: 'Requester')
            action submit() returns Requests;

            @(requires: 'Approver')
            action approve() returns Requests;

            @(requires: 'Approver')
            action reject(reason : String(200)) returns Requests;
        };

    @readonly
    entity Suppliers as projection on db.Suppliers {
        ID, name, taxId, email
    } where isActive = true;

    @readonly
    entity Materials as projection on db.Materials;

    event RequestSubmitted : {
        request_ID : UUID;
        title : String;
        submittedBy : String;
    }

    event RequestApproved : {
        request_ID : UUID;
        title : String;
        totalAmount : Decimal(15,2);
        approvedBy : String;
    }

    @readonly
    @cds.odata.valuelist
    entity Products as projection on remote.Products;
}

@(requires: 'Admin')
service AdminService @(path: '/admin') {
    entity Requests as projection on db.Requests;
    entity Suppliers as projection on db.Suppliers;
    entity Materials as projection on db.Materials;
    entity Statuses as projection on db.Statuses;
}
