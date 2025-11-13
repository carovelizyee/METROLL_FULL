@isTest public class CoilRequirementTriggerHandlerTest {
    
    @isTest	public static void TestGenerateInvoice() {
        
        List<Product_Family_Order__mdt> mdts = [SELECT Family__c, Order__c FROM Product_Family_Order__mdt ORDER BY Order__c ASC];
        
        Product2 p1 = new Product2();
        p1.Name = 'Test983731';
        p1.Family = mdts[0].Family__c;
        p1.IsActive = true;
        Product2 p2 = new Product2();
        p2.Name = 'Test983732';
        p2.Family = mdts[1].Family__c;
        p2.IsActive = true;
        insert new List<Product2> { p1, p2 };
            Material__c mat1 = new Material__c();
        mat1.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        //mat1.Product_Catalog_Name__c = prod1.Id;
        mat1.Product_is_Active__c = true;
        Material__c mat2 = new Material__c();
        mat2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat2.Product_Catalog_Name__c = p2.Id;
        mat2.Product_is_Active__c = true;
        insert new List<Material__c> { mat1, mat2 }; 
		Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = a.id;
        insert cnt;
            Account a = new Account();
        a.Name = 'Test982632';
        a.Email__c = 'test873682@test.com';
		a.Default_Bill_to_Contact__c = cnt.id;
        insert a;
        
        
        Order ord = new Order();
        ord.AccountId = a.Id;
        ord.Payment_Terms__c = 'Net 30 Days';
        ord.EffectiveDate = Date.today().addDays(-1);
        ord.Status = 'Created';
        ord.BillToContactId = cnt.Id;
        ord.Bill_To_CC_Emails__c ='test2@test.com';
        ord.valCustomerPickupWillCall__c = true;
        insert ord;              
            
            WorkOrder__c wo = new WorkOrder__c();
        wo.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        wo.Order_No_SF__c = ord.Id;
        wo.Product_to_Manufacture__c = mat2.Id;
        wo.Status__c = 'New';
        wo.Customer_Account__c = a.Id;
        wo.Priority__c = 'Medium';
        // Run the code
            Test.startTest();
        insert wo;        
        
            
 
            
            
        
        Coil_Requirement__c cr = new Coil_Requirement__c();
        cr.valMaterialID__c = mat1.id;
        cr.vProductID__c = p2.id;
        insert cr;
        
        Test.stopTest();
        delete cr;
        undelete cr;

        
    }
}