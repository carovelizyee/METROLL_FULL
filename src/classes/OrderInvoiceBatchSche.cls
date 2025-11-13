global class OrderInvoiceBatchSche implements Database.Batchable<sObject>, Schedulable {
    public static String sched = '0 0 10 * * ?';  // Every day at 10am
    global static String scheduleMe() {
        OrderInvoiceBatchSche SC = new OrderInvoiceBatchSche();
        if (Test.isRunningTest())
            return System.schedule('Invoice Completed Order Test', sched, SC);
        System.schedule('Invoice Completed Order 00', '0 0 * * * ?', new OrderInvoiceBatchSche()); System.schedule('Invoice Completed Order 15', '0 15 * * * ?', new OrderInvoiceBatchSche()); System.schedule('Invoice Completed Order 30', '0 30 * * * ?', new OrderInvoiceBatchSche());
        return System.schedule('Invoice Completed Order 45', '0 45 * * * ?', new OrderInvoiceBatchSche());
    }
    public String query;
    global void execute(SchedulableContext SC) {
        OrderInvoiceBatchSche b1 = new OrderInvoiceBatchSche();
        ID batchprocessid = Database.executeBatch(b1, 1);
    }
    private static final map<string, integer> termsMap = new Map<string, integer>{
            'Net 5 Days' => 5,
            'Net 10 Days' => 10,
            'Net 15 Days' => 15,
            'Net 30 Days' => 30,
            'Net 45 Days' => 45,
            'Net 60 Days' => 60,
            'Net 30, 1% off Net 10' => 30,
            'Net 45, 1% off Net 10' => 45,
            'Net 60, 1% off Net 10' => 60
    };
    global Database.QueryLocator start(Database.BatchableContext BC) {
        DateTime rightNow = System.now();
        if (this.query == null) {
            this.query = 'SELECT Id, Order_Due_Date__c ' +
                    'FROM Order WHERE (Invoice_Status__c = \'Invoice Not Created\' OR Invoice_Status__c = \'Partial Invoiced\') AND ((Status = \'Completed\' AND Order_Due_Date__c < LAST_N_DAYS:10 ) OR Status = \'Picked Up / Delivered\' OR Status = \'Partially Picked Up\')' +
                    'AND Order_Due_Date__c > 2021-11-15 ';
            if (Test.isRunningTest())
                this.query = 'SELECT Id, Order_Due_Date__c ' +
                        'FROM Order';
        }
        return Database.getQueryLocator(this.query);
    }

    public void execute(Database.BatchableContext info, List<Order> scope) {
        //List<Order_Line_Item__c> eligibleOLIs = new List<Order_Line_Item__c>();
        //Set<Id> eligibleOLIIds = new Set<Id>();
        Map<String, String> issuesWithOrders = new Map<String, String>();
        Set<Id> orderIds = new Set<Id>();
        Set<Id> packingSlipIds = new Set<Id>();
        for (Order ord : scope) {
            orderIds.add(ord.Id);
        }
        Map<Id, Invoice__c> invoicesToInsertMap = new Map<Id, Invoice__c>();
        List<Invoice_Line_Item__c> ilisToInsert = new List<Invoice_Line_Item__c>();
        Map<Id, Order_Line_Item__c> olisToUpdateMap = new Map<Id, Order_Line_Item__c>();
        Map<Id, Bundle_Line_Item__c> blisToUpdateMap = new Map<Id, Bundle_Line_Item__c>();

        Map<Id, Order> orderMap = new Map<Id, Order>([
                SELECT Id, Invoice_Status__c, Net_Amt_Remaining_to_be_Invoiced__c, Payment_Terms__c, AccountId,
                        valSalesTaxPercentage__c, Tax_Exempt_Order__c, Order_Payment_Discount__c, BillToContactId, (
                        SELECT Id, ProductID__c, valMaterialID__c, Order_Line_Description__c, Qty_Ordered__c, Sort_Order__c,
                                Tax_Exempt__c, Sales_Price__c, Discount_Amt__c, Invoiced__c, valMaterialRecordTypeForWorkOrder__c,
                                ProductID__r.Family, ProductID__r.Sub_Family_1__c, ProductID__r.Sub_Family_2__c, Order__c, Packing_Slip__c
                        FROM Order_Line_Items__r
                        WHERE Invoiced__c = false AND Order_Line_WO_Status__c = 'Not Applicable' AND
                        (Order_Line_WO_Status__c != 'CANCELLED' AND Order_Line_WO_Status__c != 'RETURNED')
                        ORDER BY Sort_Order__c ASC
                )
                FROM Order
                WHERE Id IN :orderIds
        ]);
        List<Bundle_Line_Item__c> BLIs = [
                SELECT id, Order_Line_Item__c, Bundle__c, Name, Invoice__c, Invoiced__c, Quantity__c, Bundle__r.Order__c, Bundle__r.Packing_Slip__c,
                        Bundle__r.WorkOrder__c,
                        Order_Line_Item__r.Id, Order_Line_Item__r.ProductID__c, Order_Line_Item__r.valMaterialID__c, Order_Line_Item__r.Order_Line_Description__c,
                        Order_Line_Item__r.Qty_Ordered__c, Order_Line_Item__r.Sort_Order__c, Order_Line_Item__r.Tax_Exempt__c, Order_Line_Item__r.Sales_Price__c,
                        Order_Line_Item__r.Discount_Amt__c, Order_Line_Item__r.Invoiced__c, Order_Line_Item__r.valMaterialRecordTypeForWorkOrder__c,
                        Order_Line_Item__r.ProductID__r.Family, Order_Line_Item__r.ProductID__r.Sub_Family_1__c, Order_Line_Item__r.ProductID__r.Sub_Family_2__c, Order_Line_Item__r.Order__c,
                        Order_Line_Item__r.Packing_Slip__c, Bundle__r.Order__r.Id, Bundle__r.Order__r.Invoice_Status__c, Bundle__r.Order__r.Net_Amt_Remaining_to_be_Invoiced__c,
                        Bundle__r.Order__r.Payment_Terms__c, Bundle__r.Order__r.AccountId, Bundle__r.Order__r.valSalesTaxPercentage__c, Bundle__r.Order__r.Tax_Exempt_Order__c,
                        Bundle__r.Order__r.Order_Payment_Discount__c, Bundle__r.Order__r.BillToContactId, Order_Line_Item__r.RecordTypeId,
                        Order_Line_Item__r.Total_Length_in_Inches__c, Order_Line_Item__r.Num_Qty_of_Pieces__c
                FROM Bundle_Line_Item__c
                WHERE Bundle__c != null AND Bundle__r.Order__c IN :orderIds AND Invoiced__c = false /*AND Bundle__r.Is_Scanned__c = true*/
                ORDER BY Order_Line_Item__r.Sort_Order__c ASC
        ];

        Map<Id, Id> oliToCustOrderIdMap = new Map<Id, Id>();
        Map<Id, Invoice_Line_Item__c> oliToIli = new Map<Id, Invoice_Line_Item__c>();

        if (BLIs.size() > 0) {
            //Id currentCustOrderId = BLIs[0].Bundle__r.Order__c;
            if (BLIs[0].Bundle__r.Order__r.Invoice_Status__c != 'Fully Invoiced' && BLIs[0].Bundle__r.Order__r.Invoice_Status__c != 'Paid in Full') {
                /*if(BLIs[0].Bundle__r.Order__r.Payment_Terms__c != null){*/
                string paymentTerms = BLIs[0].Bundle__r.Order__r.Payment_Terms__c;
                integer netDays = 0;

                if (termsMap.get(paymentTerms) != NULL && paymentTerms != null) {
                    netDays = integer.valueOf(termsMap.get(paymentTerms));
                }
                Invoice__c inv = new Invoice__c();
                inv.Customer_Order_ID__c = BLIs[0].Bundle__r.Order__c;
                inv.Account_ID__c = BLIs[0].Bundle__r.Order__r.AccountId;
                inv.Sales_Tax__c = BLIs[0].Bundle__r.Order__r.valSalesTaxPercentage__c;
                inv.Tax_Exempt_Order__c = BLIs[0].Bundle__r.Order__r.Tax_Exempt_Order__c;
                inv.Invoice_Due_Date__c = Date.today().addDays(netDays);
                inv.Payment_Terms__c = BLIs[0].Bundle__r.Order__r.Payment_Terms__c;
                inv.Payment_Discount__c = BLIs[0].Bundle__r.Order__r.Order_Payment_Discount__c;
                inv.Date_Invoiced__c = Date.today();
                inv.Flag_Invoice_is_being_Created__c = true;
                inv.Bill_To_Contact__c = BLIs[0].Bundle__r.Order__r.BillToContactId;
                inv.Invoice_Status__c = 'Sent';
                invoicesToInsertMap.put(BLIs[0].Bundle__r.Order__r.Id, inv);


                for (Bundle_Line_Item__c bli : BLIs) {
                    if (bli.Order_Line_Item__c != null &&
                            bli.Order_Line_Item__r.Order_Line_Description__c != null &&
                            bli.Order_Line_Item__r.Order_Line_Description__c.Contains('Utility') &&
                            bli.Order_Line_Item__r.Invoiced__c) {
                        //do nothing
                    }
                    else {
                        if (bli.Bundle__r.Packing_Slip__c != null) {
                            packingSlipIds.add(bli.Bundle__r.Packing_Slip__c);
                        }
                        if (bli.Order_Line_Item__c == null) {
                            if (!issuesWithOrders.containsKey(bli.Bundle__r.WorkOrder__c)) {
                                issuesWithOrders.put(bli.Bundle__r.WorkOrder__c, 'Bundle Line Item ' + bli.Name + ' does not have an associated Order Line Item.');
                            }
                            continue;
                        }

                        Invoice_Line_Item__c ili = oliToIli.get(bli.Order_Line_Item__c);
                        if (ili == null) {
                            ili = new Invoice_Line_Item__c();
                            ili.Order_Line_Item__c = bli.Order_Line_Item__c;
                            ili.Invoice__r = inv;
                            ili.Material__c = bli.Order_Line_Item__r.valMaterialID__c;
                            ili.Product__c = bli.Order_Line_Item__r.ProductID__c;
                            if (bli.Order_Line_Item__r.Order_Line_Description__c != null)
                                ili.Description__c = bli.Order_Line_Item__r.Order_Line_Description__c.abbreviate(250);
                            ili.Price__c = bli.Order_Line_Item__r.Sales_Price__c;
                            ili.Tax_Exempt__c = bli.Order_Line_Item__r.Tax_Exempt__c;
                            ili.Material_Record_Type__c = bli.Order_Line_Item__r.valMaterialRecordTypeForWorkOrder__c;
                            ili.Product_Family__c = bli.Order_Line_Item__r.ProductID__r.Family;
                            ili.Sub_Family_1__c = bli.Order_Line_Item__r.ProductID__r.Sub_Family_1__c;
                            ili.Sub_Family_2__c = bli.Order_Line_Item__r.ProductID__r.Sub_Family_2__c;
                            ili.Sort_Order__c = bli.Order_Line_Item__r.Sort_Order__c;
                            oliToIli.put(bli.Order_Line_Item__c, ili);
                            ilisToInsert.add(ili);
                        }


                        Decimal qty = 0;
                        if (bli.Order_Line_Item__r.RecordTypeId == '01246000000hrgZ') {
                            qty = bli.Quantity__c;
                        }
                        else {
                            Decimal totalLengthInches = bli.Order_Line_Item__r?.Total_Length_in_Inches__c;
                            qty = totalLengthInches == null ? 0 : (totalLengthInches / 12) * bli.Quantity__c;
                        }
                        ili.Qty__c = (ili.Qty__c == null ? 0 : ili.Qty__c) + qty;

                        if (ili.Description__c != null && ili.Description__c.contains('Utility')) {
                            ili.Qty__c = bli.Order_Line_Item__r.Qty_Ordered__c;
                        }

                        Decimal disAmount = 0;
                        if (bli.Order_Line_Item__c != null) {
                            if (bli.Order_Line_Item__r.RecordTypeId != '01246000000hrgZ' && bli.Order_Line_Item__r.Discount_Amt__c != null && bli.Order_Line_Item__r.Num_Qty_of_Pieces__c != null)
                                disAmount = bli.Order_Line_Item__r.Discount_Amt__c * (bli.Quantity__c / bli.Order_Line_Item__r.Num_Qty_of_Pieces__c);
                            if (bli.Order_Line_Item__r.RecordTypeId == '01246000000hrgZ' && bli.Order_Line_Item__r.Discount_Amt__c != null && bli.Order_Line_Item__r.Qty_Ordered__c != null)
                                disAmount = bli.Order_Line_Item__r.Discount_Amt__c * (bli.Quantity__c / bli.Order_Line_Item__r.Qty_Ordered__c);
                        }
                        ili.Discount_Amount__c = (ili.Discount_Amount__c == null ? 0 : ili.Discount_Amount__c) + disAmount;

                        if (bli.Order_Line_Item__c != null) {
                            Order_Line_Item__c oli = new Order_Line_Item__c();
                            oli.Id = bli.Order_Line_Item__c;
                            oli.Invoiced__c = true;
                            oli.Invoice_Number__r = inv;
                            oli.Packing_Slip__c = bli.Bundle__r.Packing_Slip__c;
                            olisToUpdateMap.put(oli.Id, oli);
                            oliToCustOrderIdMap.put(oli.Id, BLIs[0].Bundle__r.Order__c);
                        }

                        Bundle_Line_Item__c bliToUpdate = new Bundle_Line_Item__c();
                        bliToUpdate.Id = bli.id;
                        bliToUpdate.Invoiced__c = true;
                        bliToUpdate.Invoice__r = inv;
                        //bliToUpdate.Packing_Slip__c = bli.Bundle__r.Packing_Slip__c;
                        blisToUpdateMap.put(bliToUpdate.Id, bliToUpdate);


                    }
                }
                for (Order_Line_Item__c oli : orderMap.values()[0].Order_Line_Items__r) {
                    Invoice_Line_Item__c ili = new Invoice_Line_Item__c();
                    ili.Order_Line_Item__c = oli.id;
                    ili.Invoice__r = inv;
                    ili.Material__c = oli.valMaterialID__c;
                    ili.Product__c = oli.ProductID__c;
                    ili.Description__c = oli.Order_Line_Description__c;
                    ili.Discount_Amount__c = oli.Discount_Amt__c;
                    ili.Price__c = oli.Sales_Price__c;
                    ili.Qty__c = oli.Qty_Ordered__c;
                    ili.Tax_Exempt__c = oli.Tax_Exempt__c;
                    ili.Material_Record_Type__c = oli.valMaterialRecordTypeForWorkOrder__c;
                    ili.Product_Family__c = oli.ProductID__r.Family;
                    ili.Sub_Family_1__c = oli.ProductID__r.Sub_Family_1__c;
                    ili.Sub_Family_2__c = oli.ProductID__r.Sub_Family_2__c;
                    ili.Sort_Order__c = oli.Sort_Order__c;
                    ilisToInsert.add(ili);

                    Order_Line_Item__c oliToUpdate = new Order_Line_Item__c(); oliToUpdate.Id = oli.id; oliToUpdate.Invoiced__c = true;
                    oliToUpdate.Invoice_Number__r = inv; olisToUpdateMap.put(oliToUpdate.Id, oliToUpdate); oliToCustOrderIdMap.put(oli.Id, BLIs[0].Bundle__r.Order__c);
                }
                //}
            }

            if (invoicesToInsertMap.size() > 0) {
                OrderTriggerHandler.updateAccountTrigger = true;
                insert invoicesToInsertMap.values();
                OrderTriggerHandler.updateAccountTrigger = false;
                if (ilisToInsert.size() > 0) {
                    String debugError = '';
                    for (Invoice_Line_Item__c ili : ilisToInsert) {
                        try {
                            ili.Invoice__c = invoicesToInsertMap.get(oliToCustOrderIdMap.get(ili.Order_Line_Item__c)).Id;
                        }
                        catch (Exception ex) {
                            debugError += 'Error preparing Invoice Line Item for insert.\n';
                            debugError += ili.toString() + '\n';
                        }
                    }

                    if (String.isNotEmpty(debugError)) {
                        throw new OrderInvoiceBatchScheduleException('invoicesToInsertMap: ' + invoicesToInsertMap.toString() + '\noliToCustOrderIdMap: ' + oliToCustOrderIdMap.toString() + '\nError Details: ' + debugError);
                    }
                    OrderTriggerHandler.updateAccountTrigger = true;
                    insert ilisToInsert;
                    OrderTriggerHandler.updateAccountTrigger = false;
                }
            }

            if (olisToUpdateMap.size() > 0) {
                for (Order_Line_Item__c oli : olisToUpdateMap.values()) {
                    oli.Invoice_Number__c = oli.Invoice_Number__r.Id;
                }
                OrderTriggerHandler.updateAccountTrigger = true;
                update olisToUpdateMap.values();
                OrderTriggerHandler.updateAccountTrigger = false;
            }

            if (blisToUpdateMap.size() > 0) {
                for (Bundle_Line_Item__c bli : blisToUpdateMap.values()) {
                    bli.Invoice__c = bli.Invoice__r.Id;
                }
                OrderTriggerHandler.updateAccountTrigger = true;
                update blisToUpdateMap.values();
                OrderTriggerHandler.updateAccountTrigger = false;
            }

            if (invoicesToInsertMap.size() > 0) {
                List<Invoice_QB_Item__c> qbItems = new List<Invoice_QB_Item__c>();
                List<Invoice__c> invoicesInserted = new List<Invoice__c>();
                invoicesInserted = [
                        SELECT Id, Name, Toll_Processing_Total__c, Manufactured_Item_Total__c, Non_Manufactured_Item_Total__c, Freight_Total__c,
                                Packaging_Total__c, Misc_Services_Total__c, Sales_Tax__c, Shipping_State__c, Tax_Amount__c,
                                Customer_Order_ID__r.OrderNumber, Customer_Order_ID__r.Invoice_Status__c,
                                Customer_Order_ID__r.Net_Amt_Remaining_to_be_Invoiced__c, Customer_Order_ID__r.BillToContact.Email
                        FROM Invoice__c
                        WHERE Customer_Order_ID__c IN :orderMap.keyset() AND CreatedDate >= :datetime.now().addminutes(-1)
                ];

                Map<Id, Order> ordersToUpdateMap = new Map<Id, Order>();
                Set<String> statesForSalesTax = new Set<String>{
                        'California', 'Arizona', 'Nevada', 'Washington', 'Oregon', 'Idaho',
                        'Utah', 'Montana', 'Wyoming', 'Colorado', 'New Mexico', 'Texas'
                };
                Set<Id> invoiceIds = new Set<Id>();
                system.debug('---invoicesInserted---' + invoicesInserted);
                for (Invoice__c inv : invoicesInserted) {
                    inv.Flag_Invoice_is_being_Created__c = false;
                    inv.SendEmail__c = true;

                    if (inv.Manufactured_Item_Total__c != null && inv.Manufactured_Item_Total__c != 0) {
                        Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                        qbItem.Description__c = 'Manufactured Items Sold';
                        qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                        qbItem.QB_Invoice_Item_Name__c = 'SF Manufactured Item'; qbItem.Total_Amount__c = inv.Manufactured_Item_Total__c;
                        qbItems.add(qbItem);
                    }

                    if (inv.Non_Manufactured_Item_Total__c != null && inv.Non_Manufactured_Item_Total__c != 0) {
                        Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                        qbItem.Description__c = 'Part Items Sold';
                        qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                        qbItem.QB_Invoice_Item_Name__c = 'SF Part'; qbItem.Total_Amount__c = inv.Non_Manufactured_Item_Total__c;
                        qbItems.add(qbItem);
                    }

                    if (inv.Freight_Total__c != null && inv.Freight_Total__c != 0) {
                        Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                        qbItem.Description__c = 'Delivery Charge';
                        qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                        qbItem.QB_Invoice_Item_Name__c = 'SF Delivery Charge';
                        qbItem.Total_Amount__c = inv.Freight_Total__c; qbItems.add(qbItem);
                    }

                    if (inv.Packaging_Total__c != null && inv.Packaging_Total__c != 0) {
                        Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                        qbItem.Description__c = 'Packaging Fees';
                        qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                        qbItem.QB_Invoice_Item_Name__c = 'SF Packaging';
                        qbItem.Total_Amount__c = inv.Packaging_Total__c; qbItems.add(qbItem);
                    }

                    if (inv.Toll_Processing_Total__c != null && inv.Toll_Processing_Total__c != 0) {
                        Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                        qbItem.Description__c = 'Toll Processing Fees';
                        qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                        qbItem.QB_Invoice_Item_Name__c = 'SF Toll Processing';
                        qbItem.Total_Amount__c = inv.Toll_Processing_Total__c; qbItems.add(qbItem);
                    }

                    if (inv.Misc_Services_Total__c != null && inv.Misc_Services_Total__c != 0) {
                        Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                        qbItem.Description__c = 'Misc Fees Total';
                        qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                        qbItem.QB_Invoice_Item_Name__c = 'SF Misc Services';
                        qbItem.Total_Amount__c = inv.Misc_Services_Total__c; qbItems.add(qbItem);
                    }

                    if (inv.Sales_Tax__c != null && inv.Sales_Tax__c != 0) {
                        if (statesForSalesTax.contains(inv.Shipping_State__c)) {
                            Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                            qbItem.Description__c = inv.Shipping_State__c + ' State Agency Tax Payable';
                            qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                            qbItem.QB_Invoice_Item_Name__c = 'SF ' + inv.Shipping_State__c + ' Sales Tax';
                            qbItem.Total_Amount__c = inv.Tax_Amount__c; qbItems.add(qbItem);
                        }
                    }

                    if (inv.Customer_Order_ID__r.Net_Amt_Remaining_to_be_Invoiced__c > 0) {
                        inv.Customer_Order_ID__r.Invoice_Status__c = 'Partial Invoiced';
                    }
                    else {
                        inv.Customer_Order_ID__r.Invoice_Status__c = 'Fully Invoiced';
                    }
                    ordersToUpdateMap.put(inv.customer_Order_Id__c, inv.Customer_Order_ID__r);

                    invoiceIds.add(inv.Id);
                }
                OrderTriggerHandler.updateAccountTrigger = true;
                update invoicesInserted;
                OrderTriggerHandler.updateAccountTrigger = false;
                if (qbItems.size() > 0) {
                    insert qbItems;
                }

                if (ordersToUpdateMap.size() > 0) {
                    OrderTriggerHandler.updateAccountTrigger = true;
                    update ordersToUpdateMap.values();
                    OrderTriggerHandler.updateAccountTrigger = false;
                }

                OrderInvoiceScheEmailPDF.scheduleMe();


            }
        }

        if (issuesWithOrders.size() > 0) {
            sendEmailwithIssues(issuesWithOrders);
        }
    }

    public void sendEmailwithIssues(Map<String, String> issuesWithOrders) {
        String subject = 'Issues while creating Invoices for Workorders - ' + Datetime.now().format();
        String body = 'The following issues were encountered while creating invoices for the following Orders: <br/><br/>';
        for (String WorkOrder : issuesWithOrders.keyset()) {
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
        }
        body += '<br/>Please review.';

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        String[] toAddresses = new String[]{label.OrderInvoiceBatchSche_Issues_Emails};
        mail.setToAddresses(toAddresses);
        mail.setSubject(subject);
        mail.setHtmlBody(body);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[]{mail});
    }

    public void sendEmailwithIssues2(Map<String, String> issuesWithOrders) {
        String subject = 'Issues while creating Invoices for Workorders - ' + Datetime.now().format();
        String body = 'The following issues were encountered while creating invoices for the following Orders: <br/><br/>';
        for (String WorkOrder : issuesWithOrders.keyset()) {
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
            body += 'Work Order: ' + WorkOrder + ' - Issue: ' + issuesWithOrders.get(WorkOrder) + '<br/>';
        }
        body += '<br/>Please review.';

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        String[] toAddresses = new String[]{label.OrderInvoiceBatchSche_Issues_Emails};
        mail.setToAddresses(toAddresses);
        mail.setSubject(subject);
        mail.setHtmlBody(body);
        Messaging.sendEmail(new Messaging.SingleEmailMessage[]{mail});
    }

    global void finish(Database.BatchableContext BC) {
    }

    public class OrderInvoiceBatchScheduleException extends Exception {
    }
}