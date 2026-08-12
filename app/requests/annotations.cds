using { PurchaseService } from '../../srv/purchase-service';

annotate PurchaseService.Requests with @(
    UI: {
        HeaderInfo: {
            TypeName : 'Solicitud',
            TypeNamePlural : 'Solicitudes',
            Title : { Value: title },
            Description : { Value: createdBy }
        },
        SelectionFields : [ status_code, supplier_ID ],
        LineItem : [
            { Value: title },
            { Value: supplier_ID, Label: 'Proveedor' },
            { Value: status_code, Criticality: status.criticality },
            { Value: totalAmount },
            { Value: neededBy },
            { $Type: 'UI.DataFieldForAction', Action: 'PurchaseService.submit', Label: 'Enviar'},
            { $Type: 'UI.DataFieldForAction', Action: 'PurchaseService.approve', Label: 'Aprobar'},
        ],
        Facets : [
            { $Type: 'UI.ReferenceFacet', Label: 'General', Target: '@UI.FieldGroup#Main'},
            { $Type: 'UI.ReferenceFacet', Label: 'Lineas', Target: 'items/@UI.LineItem'}
        ],
        FieldGroup #Main : {
            Data: [ { Value: title }, { Value: supplier_ID }, { Value: neededBy },
                    { Value: status_code, Criticality: status.criticality },
                    { Value: totalAmount }
            ]
        }
    }
);

annotate PurchaseService.RequestItems with @(
    UI.LineItem: [
        { Value: material_ID, Label: 'Material' },
        { Value: quantity },
        { Value: unitPrice },
        { Value: amount }
    ]
);

annotate PurchaseService.Products with @(
    UI.LineItem: [
        { Value: ProductID, Label: 'Product' },
        { Value: ProductName },
        { Value: QuantityPerUnit },
        { Value: UnitPrice }
    ]
);

annotate PurchaseService.Suppliers with @cds.odata.valuelist;
annotate PurchaseService.Materials with @cds.odata.valuelist;
annotate PurchaseService.Requests with @odata.draft.enabled;