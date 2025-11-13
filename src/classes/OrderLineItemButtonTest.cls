@isTest
public class OrderLineItemButtonTest {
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

        Account a = new Account();
        a.Name = 'Test982632';
        a.Email__c = 'test873682@test.com';
        insert a;

        Order o = new Order();
        o.AccountId = a.Id;
        o.EffectiveDate = Date.today();
        o.Status = 'Draft';
        // Test sort turned off, add new item to bottom of list.
        o.Disable_Automatic_Line_Sorting__c = true;
        insert o;

        Order_Line_Item__c oli11 = new Order_Line_Item__c();
        oli11.Order__c = o.Id;
        oli11.ProductID__c = p1.Id;
        oli11.Length_Feet__c = 20;
        Order_Line_Item__c oli12 = new Order_Line_Item__c();
        oli12.Order__c = o.Id;
        oli12.ProductID__c = p1.Id;
        oli12.Length_Feet__c = 10;
        Order_Line_Item__c oli21 = new Order_Line_Item__c();
        oli21.Order__c = o.Id;
        oli21.ProductID__c = p2.Id;
        oli21.Qty_Ordered__c = 20;
        Order_Line_Item__c oli22 = new Order_Line_Item__c();
        oli22.Order__c = o.Id;
        oli22.ProductID__c = p2.Id;
        oli22.Qty_Ordered__c = 10;
		
		// Run the code
		Test.startTest();
        insert new List<Order_Line_Item__c> {oli21,oli11, oli12};
		
		Test.stopTest();
		insert oli22;
		// Verify Results
		System.assertEquals(3, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli11.Id].Sort_Order__c);
		System.assertEquals(2, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli12.Id].Sort_Order__c);
		System.assertEquals(1, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli21.Id].Sort_Order__c);
		System.assertEquals(4, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli22.Id].Sort_Order__c);
        
        //Delete a line item
        delete oli12;
        
		// Verify Results
		System.assertEquals(3, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli11.Id].Sort_Order__c);
		//System.assertEquals(3, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli12.Id].Sort_Order__c);
		System.assertEquals(1, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli21.Id].Sort_Order__c);
		System.assertEquals(4, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli22.Id].Sort_Order__c);      
        
        //Undelete a line item
        undelete oli12;
        
		// Verify Results
		System.assertEquals(3, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli11.Id].Sort_Order__c);
		System.assertEquals(2, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli12.Id].Sort_Order__c);
		System.assertEquals(1, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli21.Id].Sort_Order__c);
		System.assertEquals(4, [SELECT Sort_Order__c FROM Order_Line_Item__c WHERE Id = :oli22.Id].Sort_Order__c);
        
        
        o.Disable_Automatic_Line_Sorting__c = false;
        update o;
        List<Id> orderIds = new List<Id>();
        orderIds.add(o.id);
        OrderLineItemButton.sendOrderLineItem(orderIds);            
        
        
        
            
	}
}