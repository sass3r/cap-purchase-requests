import cds from '@sap/cds';

export default class PurchaseService extends cds.ApplicationService {
    async init() {
        const { Requests, RequestItems } = this.entities;
        this.before(['CREATE', 'UPDATE'], Requests, calculateTotals);
        this.on('submit', Requests, (req) => this.changeStatus(req, 'DRAFT', 'SUBMITTED'));
        this.on('approve', Requests, (req) => this.changeStatus(req, 'SUBMITTED', 'APPROVED'));
        this.on('reject', Requests, (req) => this.changeStatus(req, 'SUBMITTED', 'REJECTED'));

        this.before('submit', Requests, async (req) => { 
            const items = await SELECT.from(RequestItems).where({ request_ID: keyOf(req) });
            if (!items.length) req.reject(400, 'The request must have at least one item');
        });

        const northbreeze = await cds.connect.to('northbreeze');
        this.on('READ', 'Products', (req) => northbreeze.run(req.query))

        return super.init();
    }

    async changeStatus(req, expected, next) {
        const ID = keyOf(req);
        const request = await SELECT.one.from(Requests_(this)).where({ ID }).columns('ID', 'status_code');

        if (!request) return req.reject(404, 'Request not found');
        if (request.status_code !== expected) {
            return req.reject(400, `Expected status ${expected}, but the request is ${request.status_code}`);
        }

        await UPDATE(Requests_(this)).set({ status_code: next }).where({ ID });
        const updated = await SELECT.one.from(Requests_(this)).where({ ID });
        const event = { SUBMITTED: 'RequestSubmitted', APPROVED: 'RequestApproved' }[next];
        if(event) {
            await this.emit(event, {
                request_ID: ID,
                title: updated.title,
                totalAmount: updated.totalAmount,
                submittedBy: req.user.id,
                approvedBy: req.user.id
            });
        }
        return updated;
    }
}

const Requests_ = (srv) => srv.entities.Requests;
const keyOf = (req) => req.params.at(-1)?.ID ?? req.params.at(-1);

function calculateTotals(req) {
    const { items } = req.data;
    if(!items) return;

    let total = 0;
    for (const item of items) {
        item.amount = (item.quantity ?? 0) * (item.unitPrice ?? 0);
        total += item.amount;
    }
    req.data.totalAmount = total;
}