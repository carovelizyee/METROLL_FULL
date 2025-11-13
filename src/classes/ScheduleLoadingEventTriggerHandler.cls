public class ScheduleLoadingEventTriggerHandler {
    public static boolean runOneTime = false;
    public static void emailCustomersLoadingEventFinished(List<Schedule_Loading_Event__c> newList, Map<Id,Schedule_Loading_Event__c> oldMap){
        
        Set<Id> rfqId = new Set<Id>();
        List<Schedule_Loading_Event__c> toUpdates = new List<Schedule_Loading_Event__c>();
        List<Task> checkTask = new List<Task>();
        for(Schedule_Loading_Event__c loadingEvent : newList){
            if(loadingEvent.Number_of_Orders_to_Load__c == loadingEvent.Number_of_Orders_Loaded__c && loadingEvent.Number_of_Orders_to_Load__c > 0 && loadingEvent.RFQ__c != null && loadingEvent.Loaded_Email_Sent__c == false){
                rfqId.add(loadingEvent.RFQ__c);
                Schedule_Loading_Event__c toUpdate = new Schedule_Loading_Event__c();
                toUpdate.Id = loadingEvent.Id;
                toUpdate.Loaded_Email_Sent__c = true;
                toUpdates.add(toUpdate);
                Task ta =  new Task();
                ta.OwnerId = '0056f00000Aba8z';
                ta.WhatId = loadingEvent.id;
                ta.Subject = 'Check the COGS after the order is loaded and released.';
                ta.ActivityDate = System.today();
                ta.ReminderDateTime = System.now();
                ta.IsReminderSet = true;
                checkTask.add(ta);
            }
            
        }
        if(!runOneTime){
            
            if(toUpdates.size()>0 ){
                runOneTime = true;
                update toUpdates;
            }
            if(rfqId.size()>0){
                runOneTime = true;
                UpdateOLIs(rfqId);
            }
            Database.DMLOptions notifyOption = new Database.DMLOptions();
            notifyOption.EmailHeader.triggerUserEmail = true;
            if(checkTask.size()>0){
                Database.insert(checkTask, notifyOption);
            }
        }
        
        
    }
    
    public static void addBundles(List<Schedule_Loading_Event__c> newList){
        Set<Id> ordIds = new Set<Id>();
        List<Schedule_Loading_Event__c> sles = [SELECT id, (SELECT id, Order__c FROM Order_to_Loading_Events__r) FROM Schedule_Loading_Event__c WHERE id in :newList];
        for(Schedule_Loading_Event__c sle :sles){
            for(Order_to_Loading_Event__c ole: sle.Order_to_Loading_Events__r){
                if(ole.Order__c != null){  ordIds.add(ole.Order__c);
                }
            }
        }
        if(ordIds.size()>0){
            List<Bundle__c> bundlesToUpdate = new List<Bundle__c>(); List<Bundle__c> bundlersOnOrder = [SELECT Id, Schedule_Loading_Event__c, Order__c FROM Bundle__c WHERE Order__c IN :ordIds AND Picked_Up__c = false];
            //Deselects the Bundles
            if(!bundlersOnOrder.isEmpty()){
                for(Bundle__c bund : bundlersOnOrder){
                    if(bund.Schedule_Loading_Event__c == null){ bund.Schedule_Loading_Event__c = newList[0].Id;  bund.Selected__c = false;  bundlesToUpdate.add(bund);
                    }
                }
            }
            
            if(bundlesToUpdate.size() > 0){ update bundlesToUpdate;
            }
        }
    }
    @future
    public static void UpdateOLIs(Set<Id> rfqId){   
        
        try{
            List<Shipment__c> shipments = new List<Shipment__c>(    [SELECT id,name,Ship_or_Pick_up_Date__c,Purchase_Order__c, Purchase_Order__r.Purchase_Order_Total_Amount__c,
                                                                     (SELECT id,Order__c, Order__r.AccountId, Order__r.OrderNumber,Street__c,State__c,Zip_Code__c,Last_Email_Sent__c,
                                                                      City__c, Order__r.Account.Name, Order__r.ShipToContactId,Order__r.Order_Contact__c,Order__r.Order_Contact__r.email,
                                                                      Order__r.ShipToContact.Name, Order__r.ShipToContact.Phone, Order_Longest_Length__c, Order_Weight__c,Order__r.Order_Contact__r.EmailBouncedDate
                                                                      FROM Shipment_Delivery_Groups__r),
                                                                     (SELECT id,ProductID__c,User_Defined_COG_Rate__c,Use_user_defined_COG_rate__c FROM Order_Line_Items__r 
                                                                      WHERE ProductID__c = '01t46000003yyoh'  OR ProductID__c = '01t46000003yyohAAA' OR ProductID__c = '01t46000003yyom' OR ProductID__c = '01t46000003yyomAAA') 
                                                                     FROM Shipment__c WHERE ID IN :rfqId]);
            List<string> ccEmails = new List<String>();
            EmailTemplate et = [SELECT Id FROM EmailTemplate WHERE Name = 'Order On the Way Email'];
            List<Task> alertTaskEmailBounced = new List<Task>();
            Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage>();
            OrgWideEmailAddress owa = [select id, Address, DisplayName from OrgWideEmailAddress WHERE Address = 'info@fontana.metroll.com' limit 1];
            ccEmails.add('info@fontana.metroll.com');
            List<Order_Line_Item__c> toUpdateOLIs = new List<Order_Line_Item__c>();
            for(Shipment__c ships : shipments){
                Set<Id> conIdsSentTo = new Set<Id>();
                for(Shipment_Delivery_Group__c sdg : ships.Shipment_Delivery_Groups__r){
                    if(sdg.Order__c != null && sdg.Order__r.Order_Contact__c != null && !conIdsSentTo.contains(sdg.Order__r.Order_Contact__c) && sdg.Last_Email_Sent__c != System.today() && sdg.Order__r.Order_Contact__r.EmailBouncedDate == null){
                        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                        email.setToAddresses(new List<String> { sdg.Order__r.Order_Contact__r.email });
                        email.setCCAddresses(new List<String> { 'info@fontana.metroll.com' });  
                        email.setOrgWideEmailAddressId(owa.id);
                        email.setReplyTo('info@fontana.metroll.com');
                        email.setInReplyTo('info@fontana.metroll.com');
                        email.setTemplateId(et.Id); 
                        email.setTargetObjectId(sdg.Order__r.Order_Contact__c);
                        email.setWhatId(ships.id); 
                        email.setBccSender(false);
                        email.setUseSignature(false); 
                        email.setSaveAsActivity(true);
                        
                        messages.add(email);
                        
                        conIdsSentTo.add(sdg.Order__r.Order_Contact__c);
                    } else if(sdg.Order__r.Order_Contact__r.EmailBouncedDate != null){
                        Task newTask = new Task(); newTask.OwnerId = '';
                        newTask.ActivityDate = System.today();
                        newTask.Subject = 'Email was supposed to alert customer order is on the way, but the customer has an email that bounced recently. Please look into customer email: '+sdg.Order__r.Order_Contact__r.email;
                        newTask.WhatId = sdg.Id;
                        newTask.WhoId = sdg.Order__r.Order_Contact__c;
                        alertTaskEmailBounced.add(newTask);
                    }
                    
                }
                if(ships.Order_Line_Items__r != null && ships.Order_Line_Items__r.size()>0 
                   && ships.Purchase_Order__c != null && ships.Purchase_Order__r.Purchase_Order_Total_Amount__c != null){
                       Decimal COGs = ships.Purchase_Order__r.Purchase_Order_Total_Amount__c / ships.Order_Line_Items__r.size();
                       for(Order_Line_Item__c oli : ships.Order_Line_Items__r){
                           Order_Line_Item__c toUpdateOLI = new Order_Line_Item__c(); toUpdateOLI.id = oli.id;
                           toUpdateOLI.User_Defined_COG_Rate__c = COGs;
                           toUpdateOLI.Use_user_defined_COG_rate__c = true;
                           toUpdateOLIs.add(toUpdateOLI);
                       }
                   }
            }
            
            if(toUpdateOLIs.size()>0){ update toUpdateOLIs;
            }
            
            if (messages.size() > 0 && !Test.isRunningTest())  Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);   
            if(alertTaskEmailBounced.size()>0){ insert alertTaskEmailBounced;
            }
        }
        catch (exception e){
            
        }           
    }
    
}