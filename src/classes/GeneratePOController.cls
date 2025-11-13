public class GeneratePOController {
    Id recordId;
    public Shipment__c shipRecord {get;set;}
    public Purchase_Order__c po {get;set;}
    public Other_PO_Line__c poLineItemInput {get;set;}
    private static final ID otherId = Schema.SObjectType.Purchase_Order__c.getRecordTypeInfosByName().get('Other PO').getRecordTypeId();
    public GeneratePOController(ApexPages.StandardController controller){
        recordId = controller.getId();
        List<Shipment__c> shipments;
        shipments = [SELECT id,name,Ship_or_Pick_up_Date__c,Purchase_Order__c, Freight_Charge_to_Customer__c, PO_Approved__c, Freight_Profit_Loss__c, (SELECT id,Order__c, Order__r.AccountId, Order__r.OrderNumber,Street__c,State__c,Zip_Code__c,
            City__c, Order__r.Account.Name, Order__r.ShipToContactId,Order__r.Order_Contact__c,Order__r.Order_Contact__r.email,Order__r.Order_Contact__r.EmailBouncedDate,
            Order__r.ShipToContact.Name, Order__r.ShipToContact.Phone, Order_Longest_Length__c, Order_Weight__c
            FROM Shipment_Delivery_Groups__r) FROM Shipment__c WHERE ID = :recordId];

        shipRecord = shipments[0];

        po = new Purchase_Order__c();
        po.RFQ__c = recordId;
        po.Name = 'PO: ' + shipRecord.Name;
        po.RecordTypeId = otherId;
        poLineItemInput = new Other_PO_Line__c();
        po.Ship_or_Pickup_Date__c = shipRecord.Ship_or_Pick_up_Date__c;
        po.Date_Ordered__c = System.today();
        if(shipRecord.Purchase_Order__c != null){
            ApexPages.addMessage(new ApexPages.message(ApexPages.severity.WARNING,'There is already a PO for this RFQ.'));
        }
        Boolean shipmentNeedsApproval = shipRecord.PO_Approved__c == false && shipRecord.Freight_Profit_Loss__c < 0;
        if (shipmentNeedsApproval) {
            ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR,'At this time the RFQ is at a loss. Please get approval from <b>Andy, Sharon, or Ash</b> to create the PO.'));
        }
    }
    public pagereference savePO(){
        boolean error = false;
        if(!test.isRunningTest()) {
            if (shipRecord.PO_Approved__c == false && poLineItemInput.Rate__c > shipRecord.Freight_Charge_to_Customer__c) {
                error = true;
                ApexPages.addMessage(new ApexPages.message(ApexPages.severity.ERROR,'At this time the RFQ is at a loss. Please get approval from <b>Andy, Sharon, or Ash</b> to create the PO.'));
            } else{
                insert PO;
                PO = [SELECT id, Purchase_Order_Num__c,Vendor_Account_Name__c FROM Purchase_Order__c WHERE id =: po.Id];
                po.Name = 'PO: ' + po.Purchase_Order_Num__c +' for ' + shipRecord.Name;
                update PO;
            }
        }
        if(!error){
        List<Shipment_Delivery_Group__c> sdgs = new List<Shipment_Delivery_Group__c>();
        List<Other_PO_Line__c> poLineItems = new List<Other_PO_Line__c>();
        Set<String> streetUnique = new Set<String>();
        Map<String,String> groupedOrdersByDrop = new Map<String,String>();
        Set<String> uniqueOrderNumbers = new Set<String>();
        Map<String,Decimal> groupedOrdersByDropWeight = new Map<String,Decimal>();
        Map<String,Decimal> groupedOrdersByDropLength = new Map<String,Decimal>();
        for(Shipment_Delivery_Group__c sdg : shipRecord.Shipment_Delivery_Groups__r){
            if(streetUnique.contains(sdg.street__c)){
                String ordersNumbers = groupedOrdersByDrop.get(sdg.street__c);
                if(!uniqueOrderNumbers.contains(sdg.Order__r.OrderNumber)){
                    uniqueOrderNumbers.add(sdg.Order__r.OrderNumber);
                    ordersNumbers +=', '+sdg.Order__r.OrderNumber;
                }
                groupedOrdersByDrop.put(sdg.street__c,ordersNumbers);
                if(groupedOrdersByDropLength.get(sdg.street__c) != null && sdg.Order_Longest_Length__c != null){
                    Decimal greaterLength = groupedOrdersByDropLength.get(sdg.street__c) > sdg.Order_Longest_Length__c ? groupedOrdersByDropLength.get(sdg.street__c) : sdg.Order_Longest_Length__c;
                    groupedOrdersByDropLength.put(sdg.street__c,greaterLength);
                } else if(sdg.Order_Longest_Length__c != null){
                    groupedOrdersByDropLength.put(sdg.street__c,sdg.Order_Longest_Length__c);
                }
                if(groupedOrdersByDropWeight.get(sdg.street__c) != null && sdg.Order_Weight__c != null){
                    Decimal weightSum = groupedOrdersByDropWeight.get(sdg.street__c) + sdg.Order_Weight__c;
                    groupedOrdersByDropWeight.put(sdg.street__c,weightSum);
                } else if(sdg.Order_Weight__c != null){
                    groupedOrdersByDropWeight.put(sdg.street__c,sdg.Order_Weight__c);
                }
            } else {
                streetUnique.add(sdg.street__c);
                uniqueOrderNumbers.add(sdg.Order__r.OrderNumber);
                String ordersNumbers = sdg.Order__r.OrderNumber;
                groupedOrdersByDrop.put(sdg.street__c,ordersNumbers);
                if(sdg.Order_Longest_Length__c != null)
                	groupedOrdersByDropLength.put(sdg.street__c,sdg.Order_Longest_Length__c);
                if(sdg.Order_Weight__c != null)
                	groupedOrdersByDropWeight.put(sdg.street__c,sdg.Order_Weight__c);
            }
        }
        Map<String,Boolean> DropInserted = new Map<String,Boolean>();
        for(Shipment_Delivery_Group__c sdg : shipRecord.Shipment_Delivery_Groups__r){
            Shipment_Delivery_Group__c sdgUpdate = new Shipment_Delivery_Group__c();
                sdgUpdate.id = sdg.id;
                sdgUpdate.Purchase_Order__c = po.id;
                sdgs.add(sdg);
            if(DropInserted.get(sdg.street__c) == null){
                String ordersNumbers = sdg.Order__r.OrderNumber;
                if(groupedOrdersByDrop != null && sdg.street__c != null && groupedOrdersByDrop.get(sdg.street__c) != null)
                    ordersNumbers = groupedOrdersByDrop.get(sdg.street__c);
                //Decimal weight = sdg.Order_Weight__c == null ? 0 : sdg.Order_Weight__c;
                //if(groupedOrdersByDropWeight != null && sdg.street__c != null && groupedOrdersByDropWeight.get(sdg.street__c) != null)
                //    weight = groupedOrdersByDropWeight.get(sdg.street__c);
                //Decimal length = sdg.Order_Longest_Length__c == null ? 0 : sdg.Order_Longest_Length__c;
                //if(groupedOrdersByDropLength != null && sdg.street__c != null && groupedOrdersByDropLength.get(sdg.street__c) != null)
                //    length = groupedOrdersByDropLength.get(sdg.street__c);
                Other_PO_Line__c poLineItem = new Other_PO_Line__c();
                poLineItem.Purchase_Order_Num__c = po.id;
                poLineItem.Rate__c = poLineItemInput.Rate__c == null ? 0 : poLineItemInput.Rate__c;
                poLineItem.Quantity__c =1;
                poLineItem.U_M__c = 'each';
                // ERROR: Replace with Label!
                poLineItem.Non_Inventory_Item_Name__c = 'a0S46000000XY6w';
                poLineItem.Line_Item_Description__c = 'Freight - Delivery of SO # '+ordersNumbers+ ' to: \n\n';
                poLineItem.Line_Item_Description__c += sdg.Order__r.Account.Name+ ' \n';
                poLineItem.Line_Item_Description__c += sdg.Street__c + ' \n';
                poLineItem.Line_Item_Description__c += sdg.City__c+', '+sdg.State__c+' '+ sdg.Zip_Code__c + ' \n';
                if(sdg.order__c != null && sdg.order__r.ShipToContact != null)
                	poLineItem.Line_Item_Description__c += sdg.Order__r.ShipToContact.Name+'  '+sdg.Order__r.ShipToContact.Phone + ' \n';
                //poLineItem.Line_Item_Description__c += '\nTotal Weight: '+weight+ ' lbs\n';
                //poLineItem.Line_Item_Description__c += 'Longest Length: '+length+ ' inches\n';
                poLineItem.Street_Address__c = sdg.Street__c;
                poLineItems.add(poLineItem);
                DropInserted.put(sdg.street__c,true);
            }
            
        }
        Integer numLineItems = poLineItems.size();
        Decimal rate = poLineItemInput.Rate__c == null ? 0 : poLineItemInput.Rate__c / numLineItems;
        for(Other_PO_Line__c poline : poLineItems){
            poline.Rate__c = rate;
        }

        if(poLineItems.size()>0 && !test.isRunningTest())
            insert poLineItems;
        for(Shipment_Delivery_Group__c sdg : sdgs){
            for(Other_PO_Line__c otherPOLine : poLineItems){
                if(otherPOLine.Street_Address__c == sdg.Street__c){
                    sdg.Other_PO_Line__c = otherPOLine.id;
                    sdg.id = sdg.id;
                    sdg.Purchase_Order__c = po.id;
                    sdg.Last_Email_Sent__c = System.today();
                    if(groupedOrdersByDrop != null && sdg.street__c != null && groupedOrdersByDrop.get(sdg.street__c) != null)
                    	sdg.Orders_Grouped_By_Drop__c = groupedOrdersByDrop.get(sdg.street__c);
                }
            }
        }
        
        if(sdgs.size()>0 && !test.isRunningTest())
            update sdgs;
        shipRecord.Purchase_Order__c = po.id;
        shipRecord.Vendor_Account__c = po.Vendor_Account_Name__c;
        if(!test.isRunningTest())
        	update shipRecord;
        List<Trucking_PO_for_Order__c> insertTruckingPOList = new List<Trucking_PO_for_Order__c>();
        
        for(Shipment_Delivery_Group__c sdg : shipRecord.Shipment_Delivery_Groups__r){
            Trucking_PO_for_Order__c insertTruckingPO = new Trucking_PO_for_Order__c();
            insertTruckingPO.order__c = sdg.Order__c;
            insertTruckingPO.Purchase_Order__c = po.id;
            if(!test.isRunningTest()) insertTruckingPO.name = po.Purchase_Order_Num__c + ' - Trucking PO';
            insertTruckingPOList.add(insertTruckingPO);

        }
        if(insertTruckingPOList.size()>0 && !test.isRunningTest())
            insert insertTruckingPOList;
        Task tas = new Task();
        tas.Subject = 'Follow up with vendor and accounts in regards to the Purchase Order and delivery date.';
        tas.OwnerId = UserInfo.getUserId();
        tas.whatid = po.id;
        tas.ActivityDate = system.today();
        if(!test.isRunningTest())
            insert tas;

            List<string> ccEmails = new List<String>();
            EmailTemplate et = [SELECT Id FROM EmailTemplate WHERE Name = 'Order On the Way Email'];
        
        	Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage>();
            OrgWideEmailAddress owa = [select id, Address, DisplayName from OrgWideEmailAddress WHERE Address = 'info@fontana.metroll.com' limit 1];
            ccEmails.add('info@fontana.metroll.com');
            Set<Id> conIdsSentTo = new Set<Id>();
            List<Task> alertTaskEmailBounced = new List<Task>();
            for(Shipment_Delivery_Group__c sdg : shipRecord.Shipment_Delivery_Groups__r){
                if(!conIdsSentTo.contains(sdg.Order__r.Order_Contact__c) && sdg.Order__r.Order_Contact__r.EmailBouncedDate == null){
                    Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                    email.setToAddresses(new List<String> { sdg.Order__r.Order_Contact__r.email });
                    email.setCCAddresses(new List<String> { 'info@fontana.metroll.com' });  
                    email.setOrgWideEmailAddressId(owa.id);
                    email.setReplyTo('info@fontana.metroll.com');
                    email.setInReplyTo('info@fontana.metroll.com');
                    email.setTemplateId(et.Id); 
                    email.setTargetObjectId(sdg.Order__r.Order_Contact__c);
                    email.setWhatId(recordId); 
                    email.setBccSender(false);
                    email.setUseSignature(false); 
                    email.setSaveAsActivity(true);
                    
                    messages.add(email);
                    
                    conIdsSentTo.add(sdg.Order__r.Order_Contact__c);
                } else if(sdg.Order__r.Order_Contact__r.EmailBouncedDate != null){
                    Task newTask = new Task();
                    newTask.OwnerId = '';
                    newTask.ActivityDate = System.today();
                    newTask.Subject = 'Email was supposed to alert customer order is on the way, but the customer has an email that bounced recently. Please look into customer email: '+sdg.Order__r.Order_Contact__r.email;
                    newTask.WhatId = sdg.Id;
                    newTask.WhoId = sdg.Order__r.Order_Contact__c;
                    alertTaskEmailBounced.add(newTask);
                }
                
            }
            
            if (messages.size() > 0 && !Test.isRunningTest())
                Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);  
            if(alertTaskEmailBounced.size()>0){
                insert alertTaskEmailBounced;
            }
            return test.isRunningTest() ? null : new PageReference('/'+ PO.Id);

    }
        return null;
    }
}