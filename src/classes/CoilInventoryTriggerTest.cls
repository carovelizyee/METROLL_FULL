@isTest
public class CoilInventoryTriggerTest {
    
    @isTest
    public static void Test_SetCoilIdOnPOLineItem() {
        
        // Data setup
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
        
        // Run the code
        Test.startTest();

        Coil_Inventory__c ci = new Coil_Inventory__c();
        ci.PO_Line_No__c = poli.Id;
        ci.Material_Name__c = mat1.Id;
        ci.Coil_Weight__c = 100;
        ci.Estimated_Linear_Ft__c = 100;
        insert ci;
        
        Test.stopTest();
        
        // Verify Results
        ci = [SELECT Id, Name FROM Coil_Inventory__c WHERE Id = :ci.Id];
        poli = [SELECT Id, Coil_Id__c FROM PO_Line_Item__c WHERE Id = :poli.Id];
        System.assertEquals(ci.Name, poli.Coil_Id__c);
    }

    @isTest
    public static void Test_SetCoilIdOnPOLineItem2() {

        // Data setup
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


        // Run the code
        Test.startTest();
        ci.Coil_Cost__c = 100;
        update ci;
        Test.stopTest();

    }
}