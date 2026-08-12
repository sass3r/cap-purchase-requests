import cds from '@sap/cds';

export default async function() {
    const messaging = await cds.connect.to('messaging');

    messaging.on('PurchaseService.RequestApproved', async (msg) => {
        const { title, totalAmount, approvedBy } = msg.data;
        console.log(`>> [notification] "${title}" approved by ${approvedBy} for ${totalAmount}`);
    });

    messaging.on('PurchaseService.RequestSubmitted', async (msg) => {
        const { title, submittedBy } = msg.data;
        console.log(`>> [notification] "${title}" submitted by ${submittedBy}`);
    })
}