public class InvoiceCreateForOrder {
    private static final map<string, integer> termsMap = new Map<string, integer>{ 
        'Prepay' => 0,
        '60% Prepay & 40% C.O.D.' => 0,            
        '50% Prepay & 50% C.O.D.' => 0,                
        '25% Prepay & 75% C.O.D.' => 0,
        'C.O.D.' => 0,
        'Special Terms' => 0,            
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
            
	public static integer getTermDays(string termText){
		return termsMap.get(termText) != NULL ? termsMap.get(termText) : 0;
	}        
            
    private static final ID StockKeeping = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Stock Keeping').getRecordTypeId();
    private static final ID Manufactured = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
    private static final ID NonManufactured = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Non-Manufactured').getRecordTypeId();
    private static final ID Outsourced = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Outsourced').getRecordTypeId();
            @InvocableMethod(label='Generate Invoices')
            public static void GenerateInvoice(List<createInvoiceRequest> request) {
                Date InvoiceDate = request.get(0).InvoiceDate;
                Order oOrder = request.get(0).oOrder;
                List<Invoice_Line_Item__c> ilisToInsert = new List<Invoice_Line_Item__c>();
                Map<Id,Order_Line_Item__c> olisToUpdateMap = new Map<Id,Order_Line_Item__c>();
                
                Order orderInvoice = [SELECT Id, Invoice_Status__c, Net_Amt_Remaining_to_be_Invoiced__c, Payment_Terms__c, AccountId,
                                      valSalesTaxPercentage__c, Tax_Exempt_Order__c, Order_Payment_Discount__c, BillToContactId,
                                      (SELECT Id, ProductID__c, valMaterialID__c, Order_Line_Description__c, Qty_Ordered__c, Sort_Order__c,
                                       Tax_Exempt__c, Sales_Price__c, Discount_Amt__c, Invoiced__c, valMaterialRecordTypeForWorkOrder__c,
                                       ProductID__r.Family, ProductID__r.Sub_Family_1__c, ProductID__r.Sub_Family_2__c, Order__c
                                       FROM Order_Line_Items__r WHERE Invoiced__c = false ORDER BY Sort_Order__c ASC)
                                      FROM Order WHERE Id = :oOrder.id LIMIT 1];
                Map<Id,Id> oliToCustOrderIdMap = new Map<Id,Id>();
                Id currentCustOrderId = null;
                
                Date InvoiceDueDate = request.get(0).InvoiceDueDate != NULL ? request.get(0).InvoiceDueDate : Date.today().addDays(getTermDays(orderInvoice.Payment_Terms__c));                
                
                Invoice__c invoiceToInsert = new Invoice__c();
                invoiceToInsert.Customer_Order_ID__c = orderInvoice.Id;
                invoiceToInsert.Account_ID__c = orderInvoice.AccountId;
                invoiceToInsert.Sales_Tax__c = orderInvoice.valSalesTaxPercentage__c;
                invoiceToInsert.Tax_Exempt_Order__c = orderInvoice.Tax_Exempt_Order__c;
                invoiceToInsert.Invoice_Due_Date__c = InvoiceDueDate;
                invoiceToInsert.Payment_Terms__c = orderInvoice.Payment_Terms__c;
                invoiceToInsert.Payment_Discount__c = orderInvoice.Order_Payment_Discount__c;
                invoiceToInsert.Date_Invoiced__c = InvoiceDate;
                invoiceToInsert.Flag_Invoice_is_being_Created__c = true;
                invoiceToInsert.Bill_To_Contact__c = orderInvoice.BillToContactId;
                invoiceToInsert.Invoice_Status__c = 'Sent';
                OrderTriggerHandler.updateAccountTrigger = true;
                insert invoiceToInsert;
                OrderTriggerHandler.updateAccountTrigger = false;
                for (Order_Line_Item__c olis : orderInvoice.Order_Line_Items__r) {
                    Invoice_Line_Item__c ili = new Invoice_Line_Item__c();
                    ili.Order_Line_Item__c = olis.Id;
                    ili.Invoice__c = invoiceToInsert.Id;
                    ili.Material__c = olis.valMaterialID__c;
                    ili.Product__c = olis.ProductID__c;
                    if(olis.Order_Line_Description__c != null && olis.Order_Line_Description__c.length() > 240){
                        ili.Description__c = olis.Order_Line_Description__c.substring(0, 240);
                    } else {
                    	ili.Description__c = olis.Order_Line_Description__c;
                    }
                    ili.Discount_Amount__c = olis.Discount_Amt__c;
                    ili.Price__c = olis.Sales_Price__c;
                    ili.Qty__c = olis.Qty_Ordered__c;
                    ili.Tax_Exempt__c = olis.Tax_Exempt__c;
                    ili.Material_Record_Type__c = olis.valMaterialRecordTypeForWorkOrder__c;
                    ili.Product_Family__c = olis.ProductID__r.Family;
                    ili.Sub_Family_1__c = olis.ProductID__r.Sub_Family_1__c;
                    ili.Sub_Family_2__c = olis.ProductID__r.Sub_Family_2__c;
                    ili.Sort_Order__c = olis.Sort_Order__c;
                    ilisToInsert.add(ili);
                    
                    olis.Invoiced__c = true;
                    olis.Invoice_Number__c = invoiceToInsert.Id;
                    olisToUpdateMap.put(olis.Id,olis);
                }
                if(ilisToInsert.size()>0){
                	OrderTriggerHandler.updateAccountTrigger = true;
                	insert ilisToInsert;
                }
                if(olisToUpdateMap.size()>0){
                    OrderTriggerHandler.updateAccountTrigger = true;
                    update olisToUpdateMap.values();
                    OrderTriggerHandler.updateAccountTrigger = false;
                }

                    List<Invoice_QB_Item__c> qbItems = new List<Invoice_QB_Item__c>();
                    List<Invoice__c> invoicesInserted = new List<Invoice__c>();
                    invoicesInserted = [SELECT Id, Name, Toll_Processing_Total__c, Manufactured_Item_Total__c, Non_Manufactured_Item_Total__c, Freight_Total__c,
                                        Packaging_Total__c, Misc_Services_Total__c, Sales_Tax__c, Shipping_State__c, Tax_Amount__c,
                                        Customer_Order_ID__r.OrderNumber, Customer_Order_ID__r.Invoice_Status__c, 
                                        Customer_Order_ID__r.Net_Amt_Remaining_to_be_Invoiced__c, Customer_Order_ID__r.BillToContact.Email
                                        FROM Invoice__c WHERE Customer_Order_ID__c = :orderInvoice.Id AND CreatedDate >= :datetime.now().addminutes(-1)];
                    
                    Map<Id,Order> ordersToUpdateMap = new Map<Id,Order>();
                    Set<String> statesForSalesTax = new Set<String> { 'California', 'Arizona', 'Nevada', 'Washington', 'Oregon', 'Idaho', 
                        'Utah', 'Montana', 'Wyoming', 'Colorado', 'New Mexico', 'Texas' };
                            Set<Id> invoiceIds = new Set<Id>();
                    system.debug('---invoicesInserted---' + invoicesInserted);
                    for (Invoice__c inv : invoicesInserted) {
                        inv.Flag_Invoice_is_being_Created__c = false;
                        
                        if (inv.Manufactured_Item_Total__c != null && inv.Manufactured_Item_Total__c != 0) { Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                            qbItem.Description__c = 'Manufactured Items Sold';
                            qbItem.InvoiceID__c = inv.Id;  qbItem.Name = inv.Name;
                            qbItem.QB_Invoice_Item_Name__c = 'SF Manufactured Item';
                            qbItem.Total_Amount__c = inv.Manufactured_Item_Total__c; qbItems.add(qbItem);
                        }
                        
                        if (inv.Non_Manufactured_Item_Total__c != null && inv.Non_Manufactured_Item_Total__c != 0) {  Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                            qbItem.Description__c = 'Part Items Sold';
                            qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                            qbItem.QB_Invoice_Item_Name__c = 'SF Part';
                            qbItem.Total_Amount__c = inv.Non_Manufactured_Item_Total__c;  qbItems.add(qbItem);
                        }
                        
                        if (inv.Freight_Total__c != null && inv.Freight_Total__c != 0) {  Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                            qbItem.Description__c = 'Delivery Charge';
                            qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                            qbItem.QB_Invoice_Item_Name__c = 'SF Delivery Charge';
                            qbItem.Total_Amount__c = inv.Freight_Total__c; qbItems.add(qbItem);
                        }
                        
                        if (inv.Packaging_Total__c != null && inv.Packaging_Total__c != 0) { Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                            qbItem.Description__c = 'Packaging Fees';
                            qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                            qbItem.QB_Invoice_Item_Name__c = 'SF Packaging';
                            qbItem.Total_Amount__c = inv.Packaging_Total__c;  qbItems.add(qbItem);
                        }
                        
                        if (inv.Toll_Processing_Total__c != null && inv.Toll_Processing_Total__c != 0) {  Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                            qbItem.Description__c = 'Toll Processing Fees';
                            qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                            qbItem.QB_Invoice_Item_Name__c = 'SF Toll Processing';
                            qbItem.Total_Amount__c = inv.Toll_Processing_Total__c;  qbItems.add(qbItem);
                        }
                        
                        if (inv.Misc_Services_Total__c != null && inv.Misc_Services_Total__c != 0) {   Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                            qbItem.Description__c = 'Misc Fees Total';
                            qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                            qbItem.QB_Invoice_Item_Name__c = 'SF Misc Services';
                            qbItem.Total_Amount__c = inv.Misc_Services_Total__c;  qbItems.add(qbItem);
                        }
                        
                        if (inv.Sales_Tax__c != null && inv.Sales_Tax__c != 0) {  if (statesForSalesTax.contains(inv.Shipping_State__c)) {
                                Invoice_QB_Item__c qbItem = new Invoice_QB_Item__c();
                                qbItem.Description__c = inv.Shipping_State__c + ' State Agency Tax Payable';
                                qbItem.InvoiceID__c = inv.Id; qbItem.Name = inv.Name;
                                qbItem.QB_Invoice_Item_Name__c = 'SF ' + inv.Shipping_State__c + ' Sales Tax';
                                qbItem.Total_Amount__c = inv.Tax_Amount__c;  qbItems.add(qbItem);
                            }
                        }
                        
                        if (inv.Customer_Order_ID__r.Net_Amt_Remaining_to_be_Invoiced__c > 0) {  inv.Customer_Order_ID__r.Invoice_Status__c = 'Partial Invoiced';
                        } else {
                            inv.Customer_Order_ID__r.Invoice_Status__c = 'Fully Invoiced';
                        }
                        ordersToUpdateMap.put(inv.customer_Order_Id__c,inv.Customer_Order_ID__r);
                        
                        invoiceIds.add(inv.Id);
                    }
                    OrderTriggerHandler.updateAccountTrigger = true;
                    update invoicesInserted;
                    OrderTriggerHandler.updateAccountTrigger = false;
                    if (qbItems.size() > 0) {  insert qbItems;
                    }
                    
                    if (ordersToUpdateMap.size() > 0) {
                        OrderTriggerHandler.updateAccountTrigger = true;
                        update ordersToUpdateMap.values();
                        OrderTriggerHandler.updateAccountTrigger = false;
                    }
                    
                
            }          
    public class createInvoiceRequest{
        
        @InvocableVariable
        public Date InvoiceDueDate;
        @InvocableVariable
        public Date InvoiceDate;        
        @InvocableVariable
        public Order oOrder;       
        
    }
    
}