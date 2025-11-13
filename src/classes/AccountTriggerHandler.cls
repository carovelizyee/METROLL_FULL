public class AccountTriggerHandler {
    public static Boolean runOnce = false;
    private static final ID StockKeeping = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Stock Keeping').getRecordTypeId();
    private static final ID Manufactured = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
    private static final ID NonManufactured = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Non-Manufactured').getRecordTypeId();
    private static final ID Outsourced = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Outsourced').getRecordTypeId();
    public static void UpdateAccountStatus(List<Account> newList,Map<Id, Account> oldList) {
        if(!runOnce){
            Set<Id> accIds = new Set<Id>();
            Set<Id> accInBadStanding = new Set<Id>();
            Set<Id> accInGoodStanding = new Set<Id>();
            for(Account acc : newList){
                accIds.add(acc.Id);
            }
            
            Map<id,Account> Accounts = new Map<id,Account>([SELECT id, Overdue_Invoices__c,Grace_Period__c,
                                                            (SELECT id, aging__c, Invoice_Balance_Remaining__c FROM Invoices__r) 
                                                            FROM Account WHERE id IN : accIds]);
            for(Account acc : newList){
                Account accInvoices = Accounts.get(acc.Id);
                if(oldList != null)
                    Account oldAcc = oldList.get(acc.Id);
                Boolean goodAccount = true;
                acc.Order_Release_Status__c = 'Good Credit Standing';
                acc.Overdue_Invoices__c = false;
                if(acc.Account_Credit_Available__c < 0){
                    acc.Overdue_Invoices__c = true;
                    acc.Order_Release_Status__c = 'On hold – Do Not Release The Order';
                    accInBadStanding.add(acc.Id);
                    goodAccount = false;
                }
                Decimal gracePeriod = acc.Grace_Period__c != null ? acc.Grace_Period__c : 0;
                if(accInvoices != null && goodAccount){
                    for(Invoice__c inv : accInvoices.Invoices__r){
                        if(inv.Aging__c > gracePeriod && inv.Invoice_Balance_Remaining__c > 0){
                            acc.Overdue_Invoices__c = true;
                            acc.Order_Release_Status__c = 'On hold – Do Not Release The Order';
                            accInBadStanding.add(acc.Id);
                            goodAccount = false;
                        }
                    }
                }
                system.debug(goodAccount + ' '+ acc.Name);
                if(goodAccount)
                    accInGoodStanding.add(acc.Id);
            }
            List<Order> updateOrderToAccountHold = new List<Order>();
            if(accInBadStanding.Size()>0)
                updateOrderToAccountHold = new List<Order>([SELECT id, Status, (Select id FROM WorkOrders__r)
                                                              FROM Order
                                                              WHERE AccountId IN: accInBadStanding
                                                              AND (Status = 'Created' OR Status = 'In Progress') ]);
            List<Order> ordersToUpdate = new List<Order>();
            if(updateOrderToAccountHold.size()>0){
                for(Order ord : updateOrderToAccountHold){
                    ord.status = 'Credit Hold';
                    ordersToUpdate.add(ord);
                }
            }
            
            List<Order> updateOrderToAccountGood = new List<Order>();
            if(accInGoodStanding.Size()>0)
                updateOrderToAccountGood = new List<Order>([SELECT id, Status, (Select id FROM WorkOrders__r)
                                                                         FROM Order
                                                                         WHERE AccountId IN: accInGoodStanding
                                                                         AND Status = 'Credit Hold']);
            
            if(updateOrderToAccountGood.size()>0){
                for(Order ord : updateOrderToAccountGood){
                    ord.status = 'Created'; 
                    if(ord.workorders__r != null){
                    	ord.status = 'In Progress';
                    }
                    ordersToUpdate.add(ord);
                }
            }
            if(ordersToUpdate.size()>0 && OrderTriggerHandler.runOnceTrigger == false){
                OrderTriggerHandler.runOnceTrigger = true;
                runOnce = true;
                update ordersToUpdate;
            }
            
            runOnce = true;
        }
    }
}