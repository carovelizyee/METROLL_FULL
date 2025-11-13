@isTest
public class BatchToSaveAndSendAcknowledgementTest {
    @testSetup
	public static void createOrderRec() {
		
       	Product2 p1 = new Product2();
        p1.Name = 'Test983731';
        p1.IsActive = true;
        insert p1;        

        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = acc.id;
        insert cnt;
        
        Account acc = new Account();
        acc.Name = 'Test982632';
        acc.Email__c = 'test873682@test.com';
        acc.ShippingCity = 'San Diego';
        acc.ShippingStreet = '123 Street Test';
        acc.ShippingStateCode = 'CA';
        acc.ShippingPostalCode = '92020';
        acc.BillingCity = 'San Diego';
        acc.BillingStreet = '123 Street Test';
        acc.BillingStateCode = 'CA';
        acc.BillingPostalCode = '92020';
        acc.Default_Bill_to_Contact__c = cnt.Id;
        acc.Terms__c = 'Prepay';
        insert acc;        

        Order or2 = new Order();
        or2.AccountId = acc.Id;
        or2.ShipToContactId = cnt.Id;
        or2.EffectiveDate = Date.today();
        or2.Status = 'Created';
        or2.Confirmation_Email_Sent__c = null;
        or2.Status = 'In Progress';
        or2.Number_of_WorkOrder_on_Hold__c = 1;
        or2.Release_Order_into_Production__c =true;
        or2.valCustomerPickupWillCall__c = true;
        insert or2; 
        
        Order_Line_Item__c or1 = new Order_Line_Item__c();
        or1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        or1.Order__c = or2.Id;
        or1.Order_Line_WO_Status__c = 'Pending Work Order';
        or1.Order_Line_Description__c = '';
        or1.Qty_Ordered__c = 12;
        or1.ProductID__c = p1.Id;
        or1.Length_Feet__c = 20;       
        insert or1;
        Material__c mat= new Material__c();
        mat.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat.Product_is_Active__c = true;
        insert mat ;

        WorkOrder__c workOrder =  new WorkOrder__c();
        workOrder.Customer_Account__c=acc.id;
        workOrder.Status__c ='New';
        workOrder.Priority__c ='Medium';
        workOrder.Product_to_Manufacture__c=mat.id;
        workOrder.Order_No_SF__c= or2.Id;    
        workOrder.RecordTypeId = '01246000000hrhpAAA';
        Insert workOrder;    
        
       
                
    }
    @isTest
    public static void TestSendOrderEmail(){
        
         Database.executeBatch(new BatchToSaveAndSendAcknowledgementEmail());
         String CRON_EXP = '0 0 * * * ?';
        String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new BatchToSaveAndSendAcknowledgementEmail());
            CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
            System.assertEquals(CRON_EXP, ct.CronExpression);
            System.assertEquals(0, ct.TimesTriggered);
        
        	
        
    }
}