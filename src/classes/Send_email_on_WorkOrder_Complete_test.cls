@IsTest
public class Send_email_on_WorkOrder_Complete_test 
{
    @IsTest
    private static void testTrigger()
    {
        Account acc = new Account();
        acc.Name = 'Account Test';
        acc.Email__c = 'test873682@test.com';
        insert acc;
        Order order = new Order();
        order.AccountId = acc.Id;
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.EffectiveDate = Date.today();
        
        insert order;
        
        Id Coil_recordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Coil').getRecordTypeId();
        Id Manufactured_recordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        
        Material__c MatCoil =  new Material__c();
        MatCoil.Coil_Gauge__c = '16 GA';
        //MatCoil.Coil_Quantity_on_Hand__c = 1001;
        MatCoil.Coil_Width__c = '10.500';
        MatCoil.Coil_Paint_System__c = 'SMP';
        MatCoil.Coil_Grade__c = '30 GR';
        MatCoil.Coil_Substrate__c = 'Copper';
        MatCoil.Coil_Speciality_Finish__c = 'Embossed';
        MatCoil.Product_is_Active__c = true;
        MatCoil.Name = 'INITIAL Test Coil';
        
        Matcoil.RecordTypeId = Coil_recordTypeId;
        insert MatCoil;
            
		Material__c MatMan = new Material__c();
        MatMan.Name = '7L22AZ50NABR';
        MatMan.Material_Description__c = '7.1 LongSpan - 22GA - Galvalume - Bare';        

        MatMan.RecordTypeId = Manufactured_recordTypeId;
        insert MatMan;
        
        WorkOrder__c Work_Order = new WorkOrder__c();
        Work_Order.Customer_Account__c = acc.Id;
        Work_Order.Customer_Order_No__c = '00000';
        Work_Order.Priority__c = 'Low';
        Work_Order.Status__c = 'New';
        Work_Order.Delivery_Area__c = 'Local';
        Work_Order.Product_to_Manufacture__c = MatMan.Id;
        Work_Order.Needed_Coil_Name__c = MatCoil.Id;
        Work_Order.Work_Order_Total_Linear_Ft__c =-1000;
        Work_Order.Order_No_SF__c = order.id;
        insert Work_Order;
        
        Test.startTest();
           WorkOrder__c afterInsert = [Select Id ,Status__c From WorkOrder__c Where Id=:Work_Order.Id];
           afterInsert.Status__c = 'Completed';
           update afterInsert;
        Test.stopTest();   
    }
    
    
}