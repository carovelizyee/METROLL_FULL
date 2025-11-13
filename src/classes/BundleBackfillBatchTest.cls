@isTest
public with sharing class BundleBackfillBatchTest {
    
    static testMethod void test_batch(){

        // Data setup
        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = a.id;
        insert cnt;
        Account account = new Account();
        account.Name = 'test';
        account.Email__c = 'test873682@test.com';
        account.Default_Bill_to_Contact__c = cnt.Id;
        insert account;
        
        Order order = new Order();
        order.AccountId = account.Id;
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
        order.Tax_Exempt_Order__c = true;
        insert order;

        Product2 prod = new Product2();
        prod.Name = 'Test834743';
        prod.IsActive = true;
        insert prod;

        Material__c material = new Material__c();
        material.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        material.Product_Catalog_Name__c = prod.Id;
        material.Product_is_Active__c = true;
        insert new List<Material__c> { material };  

        WorkOrder__c wo = new WorkOrder__c();
        wo.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        wo.Order_No_SF__c = order.Id;
        wo.Product_to_Manufacture__c = material.Id;
        wo.Status__c = 'New';
        wo.Customer_Account__c = account.Id;
        wo.Priority__c = 'Medium';
        wo.Delivery_Area__c = 'Bakersfield';
        wo.sk_Qty_to_Make__c = 1;
        wo.Work_Order_Due_Date__c = Date.today().addDays(7);
        wo.Machine__c = 'EconoRib Roll Former';
        wo.Pre_Step_Machine__c = 'Bradbury Panther Club Slitter';
        insert wo;           

        Order_Line_Item__c oli = new Order_Line_Item__c();
        oli.Order__c = order.Id;
        oli.ProductID__c = prod.Id;
        oli.Work_Order_Number__c = wo.Id;
        oli.Sales_Price__c = 100;
        oli.Qty_Ordered__c = 5;
        oli.Num_Qty_of_Pieces__c = 5;
        oli.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        oli.Order_Line_WO_Status__c = 'Work Order Created';
        oli.Length_Inches__c = 100;
        insert oli;

        Bundle__c bundle = new Bundle__c();
        insert bundle;

        Bundle_Line_Item__c bli = new Bundle_Line_Item__c();
        bli.Order_Line_Item__c = oli.Id;
        bli.Bundle__c = bundle.Id;
        bli.Quantity__c = 50;
        insert bli;

        bundle.Machine__c = null;
        bundle.Pre_Step_Machine__c = null;
        bundle.Total_Linear_Ft_Used__c = null;
        update bundle;

        // Run the code
        Test.startTest();
        BundleBackfillBatch batch = new BundleBackfillBatch();
        Database.executeBatch(batch, 1); // Small batch size for test
        Test.stopTest();

        // Verify that fields were updated
        Bundle__c updatedBundle = [SELECT Id, Machine__c, Pre_Step_Machine__c, Total_Linear_Ft_Used__c FROM Bundle__c WHERE Id = :bundle.Id];
        System.assertEquals('EconoRib Roll Former', updatedBundle.Machine__c);
        System.assertEquals('Bradbury Panther Club Slitter', updatedBundle.Pre_Step_Machine__c);
        System.assertEquals((oli.Length_Inches__c * bli.Quantity__c) / 12, updatedBundle.Total_Linear_Ft_Used__c);
    }
}