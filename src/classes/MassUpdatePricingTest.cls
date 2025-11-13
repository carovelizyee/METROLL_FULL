@isTest
public class MassUpdatePricingTest {
    @isTest
	public static void Test1() {
        
        List<Product_Family_Order__mdt> mdts = [SELECT Family__c, Order__c FROM Product_Family_Order__mdt ORDER BY Order__c ASC];
        
        Product2 p1 = new Product2();
        p1.Name = 'PBR26AZ50SMCL';
        p1.Family = mdts[0].Family__c;
        p1.IsActive = true;
        Product2 p2 = new Product2();
        p2.Name = 'Test983732';
        p2.Family = mdts[1].Family__c;
        p2.IsActive = true;
        Product2 p3 = new Product2();
        p3.Name = 'Freight-RT';
        p3.Family = 'SERVICES';
        p3.IsActive = true;
        Product2 p4 = new Product2();
        p4.Name = 'Freight-JS';
        p4.Family = 'SERVICES';
        p4.IsActive = true;
        insert new List<Product2> { p1, p2, p3, p4 };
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
        a.ShippingCity = 'San Diego';
        a.ShippingStreet = '123 Street Test';
        a.ShippingStateCode = 'CA';
        a.ShippingPostalCode = '92020';
        a.BillingCity = 'San Diego';
        a.BillingStreet = '123 Street Test';
        a.BillingStateCode = 'CA';
        a.BillingPostalCode = '92020';
        a.Default_Bill_to_Contact__c = cnt.Id;
        insert a;
        
        Opportunity opp = new Opportunity();
        opp.AccountId = a.id;
        opp.Name = 'test company opportunity';
        opp.CloseDate = date.today();
        opp.StageName = 'Proposal';
        opp.Pricebook2Id = '01s46000003EqJI';
        opp.Order_Generated__c = false;
        insert opp;

        Quote o = new Quote();
        o.Lookup__c = a.Id;
        o.Order_Due_Date__c = date.today();
        o.Name = 'test Company Quote';
        o.OpportunityId = opp.id;
        o.Customer_Pickup_Will_Call__c = true;
        insert o;
        Quote_Line_Estimate__c qle11 = new Quote_Line_Estimate__c();
        qle11.Quote__c = o.Id;
        qle11.Product__c = p1.Id;
        qle11.Length_Feet__c = 20;
        insert qle11;

        Test.startTest();
		Test.setCurrentPage(Page.MassUpdatePricingOLI);
        
        apexpages.currentpage().getparameters().put('recordId', o.Id);
        apexpages.currentpage().getparameters().put('SObjectName', 'Quote_Line_Estimate__c');
        apexpages.currentpage().getparameters().put('lookupField', 'Quote__c');
        apexpages.currentpage().getparameters().put('displayField', 'Line_Item_Description__c');
		apexpages.currentpage().getparameters().put('sortField', 'Sort_Order__c');
        
        MassUpdatePricing MassDeleteController = new MassUpdatePricing();
        MassDeleteController.confirm();
        MassDeleteController.selectAll();
        MassDeleteController.cancel();
        MassDeleteController.updateLines();
        MassDeleteController.Next200();

        Test.stopTest();

    }

}