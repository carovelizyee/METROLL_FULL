@istest
public class OrderNewOLIButton_EXT_Test {
	@isTest
    public static void Test_OLI() {
        
        // Data setup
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
        insert cnt;
            Account a = new Account();
        a.Name = 'Test982632';
        a.Email__c = 'test873682@test.com';
		a.Default_Bill_to_Contact__c = cnt.id;
        insert a;
                    
        Order o = new Order();
        o.AccountId = a.Id;
        o.EffectiveDate = Date.today();
        o.Status = 'Draft';
        o.valCustomerPickupWillCall__c = true;
        insert o;
        
        Test.setCurrentPage(Page.OrderNewOLIButtonOverride);
        
        apexpages.currentpage().getparameters().put('id', o.Id);
        
        ApexPages.StandardController sc = new ApexPages.StandardController(o);
        
        OrderNewOLIButton_EXT controller = new OrderNewOLIButton_EXT(sc);
        
        controller.step1();
        controller.orderline.ProductID__c= p1.id;
        controller.step2();
        controller.step2Reset();
        controller.completed();
        controller.completedReset();
        controller.gotItText = label.Inventory_Bypass_Text;
        controller.completedReset();
        

    }
}