@isTest
public class QuoteLineEstimateTest {

    
    @isTest
	public static void Test_SortLineItems() {
		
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
		
        
        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = a.id;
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

        Quote_Line_Estimate__c oli11 = new Quote_Line_Estimate__c();
        oli11.Quote__c = o.Id;
        oli11.Product__c = p1.Id;
        oli11.Length_Feet__c = 20;
        oli11.Sales_Price__c = 10;
        oli11.Length_Feet__c = 90;
        oli11.Num_Qty_of_Pieces__c = 10;
        Quote_Line_Estimate__c oli12 = new Quote_Line_Estimate__c();
        oli12.Quote__c = o.Id;
        oli12.Product__c = p1.Id;
        oli12.Length_Feet__c = 10;
        oli12.Length_Feet__c = 80;
        oli12.Num_Qty_of_Pieces__c = 10;
        Quote_Line_Estimate__c oli21 = new Quote_Line_Estimate__c();
        oli21.Quote__c = o.Id;
        oli21.Product__c = p2.Id;
        oli21.valQty__c = 20;
        oli21.Length_Feet__c = 70;
        oli21.Num_Qty_of_Pieces__c = 10;
        Quote_Line_Estimate__c oli22 = new Quote_Line_Estimate__c();
        oli22.Quote__c = o.Id;
        oli22.Product__c = p2.Id;
        oli22.valQty__c = 10;
        oli22.Length_Feet__c = 60;
        oli22.Num_Qty_of_Pieces__c = 10;
		
		// Run the code
		Test.startTest();
		insert new List<Quote_Line_Estimate__c> { oli11, oli12, oli21, oli22 };
		Test.stopTest();
		
		// Verify Results
		System.assertEquals(1, [SELECT Sort_Order__c FROM Quote_Line_Estimate__c WHERE Id = :oli11.Id].Sort_Order__c);
		System.assertEquals(2, [SELECT Sort_Order__c FROM Quote_Line_Estimate__c WHERE Id = :oli12.Id].Sort_Order__c);
		System.assertEquals(3, [SELECT Sort_Order__c FROM Quote_Line_Estimate__c WHERE Id = :oli21.Id].Sort_Order__c);
		System.assertEquals(4, [SELECT Sort_Order__c FROM Quote_Line_Estimate__c WHERE Id = :oli22.Id].Sort_Order__c);
        
        //Delete a line item
        delete oli12;
        
		// Verify Results
		System.assertEquals(1, [SELECT Sort_Order__c FROM Quote_Line_Estimate__c WHERE Id = :oli11.Id].Sort_Order__c);
		System.assertEquals(2, [SELECT Sort_Order__c FROM Quote_Line_Estimate__c WHERE Id = :oli21.Id].Sort_Order__c);
		System.assertEquals(3, [SELECT Sort_Order__c FROM Quote_Line_Estimate__c WHERE Id = :oli22.Id].Sort_Order__c);
        
        //Undelete a line item
        undelete oli12;
        
		// Verify Results
		System.assertEquals(1, [SELECT Sort_Order__c FROM Quote_Line_Estimate__c WHERE Id = :oli11.Id].Sort_Order__c);
		System.assertEquals(2, [SELECT Sort_Order__c FROM Quote_Line_Estimate__c WHERE Id = :oli12.Id].Sort_Order__c);
		System.assertEquals(3, [SELECT Sort_Order__c FROM Quote_Line_Estimate__c WHERE Id = :oli21.Id].Sort_Order__c);
		System.assertEquals(4, [SELECT Sort_Order__c FROM Quote_Line_Estimate__c WHERE Id = :oli22.Id].Sort_Order__c);  
        
        
        // Test sort turned off, add new item to bottom of list.
        o.Disable_Automatic_Line_Sorting__c = true;
        update o;
        
        Quote_Line_Estimate__c oli23 = new Quote_Line_Estimate__c();
        oli23.Quote__c = o.Id;
        oli23.Product__c = p2.Id;
        oli23.valQty__c = 5;
        
        insert oli23;
        
        System.assertEquals(1, [SELECT Sort_Order__c FROM Quote_Line_Estimate__c WHERE Id = :oli11.Id].Sort_Order__c);
		System.assertEquals(2, [SELECT Sort_Order__c FROM Quote_Line_Estimate__c WHERE Id = :oli12.Id].Sort_Order__c);
		System.assertEquals(3, [SELECT Sort_Order__c FROM Quote_Line_Estimate__c WHERE Id = :oli21.Id].Sort_Order__c);
		System.assertEquals(4, [SELECT Sort_Order__c FROM Quote_Line_Estimate__c WHERE Id = :oli22.Id].Sort_Order__c);
        System.assertEquals(5, [SELECT Sort_Order__c FROM Quote_Line_Estimate__c WHERE Id = :oli23.Id].Sort_Order__c);
        
	}

}