@isTest
public class BatchCoilClearanceLFTest {
    @testSetup
	public static void createOrderRec() {
		
       	Material__c mat1 = new Material__c();
        mat1.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        mat1.Product_is_Active__c = true;
        Material__c mat2 = new Material__c();
        mat2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        mat2.Product_is_Active__c = true;
        insert new List<Material__c> { mat1, mat2 };

        Contact cnt = new Contact();
        cnt.LastName = 'Test873682';
        cnt.Email = 'test873682@test.com';
        insert cnt;

        Account a = new Account();
        a.Name = 'Test982632';
        a.Email__c = 'test873682@test.com';
        a.Default_Bill_to_Contact__c = cnt.id;
        a.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Vendor').getRecordTypeId();
        insert a;  

        Purchase_Order__c po = new Purchase_Order__c();
        po.Name = 'Test146223';
        po.Vendor_Account_Name__c = a.id;
        insert po;

        PO_Line_Item__c poli = new PO_Line_Item__c();
        poli.Material_Name__c = mat1.Id;
        poli.Metroll_PO_Number__c = po.Id;
        insert poli;

        WorkOrder__c wo = new WorkOrder__c();
        wo.Needed_Coil_Name__c = mat1.Id;
        wo.Status__c = 'Inventory Hold';
        wo.Product_to_Manufacture__c = mat2.Id;
        insert wo;

        Coil_Inventory__c ci = new Coil_Inventory__c();
        ci.PO_Line_No__c = poli.Id;
        ci.Material_Name__c = mat1.Id;
        ci.Coil_Weight__c = 100;
        ci.Estimated_Linear_Ft__c = 100;
        insert ci;
        
        Clearance_Product__c ClearanceProduct = new Clearance_Product__c();
        Schema.SObjectType.Clearance_Product__c.getRecordTypeInfosByName().get('Finished Product').getRecordTypeId();
        ClearanceProduct.Approved_for_Portal__c = true;
        ClearanceProduct.Coil_Color__c = 'BM Brown';
        ClearanceProduct.Coil_Gauge__c = '12 GA';
        ClearanceProduct.Coil_Grade__c = '50 GR';
        ClearanceProduct.Coil_Paint_System__c ='PVDF';
        ClearanceProduct.Coil_PO_Line_Item__c = poli.id;
        INSERT ClearanceProduct;

        Clearance_Coil_to_Products__c ClearanceCoiltoProducts = new Clearance_Coil_to_Products__c();
        ClearanceCoiltoProducts.Clearance_Product__c = ClearanceProduct.Id;
        ClearanceCoiltoProducts.Name = 'test product';
        INSERT ClearanceCoiltoProducts;
       
                
    }
    @isTest
    public static void TestSendOrderEmail(){
        
         Database.executeBatch(new BatchCoilClearanceLF());
         String CRON_EXP = '0 0 * * * ?';
        String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new BatchCoilClearanceLF());
            CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
            System.assertEquals(CRON_EXP, ct.CronExpression);
            System.assertEquals(0, ct.TimesTriggered);
        
        	
        
    }
}