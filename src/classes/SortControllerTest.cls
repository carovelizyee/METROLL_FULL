@isTest
private class SortControllerTest {

	private static testMethod void test() {
		
        Account account = new Account();
        account.Name = 'test';
        account.Email__c = 'test873682@test.com';
        
        insert account;
        
        Order order = new Order();
        order.AccountId = account.Id;
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.EffectiveDate = Date.today();
        
        insert order;
        
        Product2 product = new Product2();
        product.Name = 'test';
        product.Family = 'SERVICES';
        product.Sub_Family_1__c = 'MISC'; 
        product.Material_Record_Type__c = 'Not Applicable';
        product.QuantityUnitOfMeasure = 'LF';
	    product.IsActive = true;
        
	    insert product;
        
        Order_Line_Item__c orderLineItem = new Order_Line_Item__c();
        orderLineItem.ProductID__c  = product.Id;
        orderLineItem.Qty_Ordered__c = 10; 
        orderLineItem.Order__c = order.Id;
        insert orderLineItem;

        Test.startTest();
		Test.setCurrentPage(Page.Sort);
        
        apexpages.currentpage().getparameters().put('recordId', order.Id);
        apexpages.currentpage().getparameters().put('SObjectName', 'Order_Line_Item__c');
        apexpages.currentpage().getparameters().put('lookupField', 'Order__c');
        apexpages.currentpage().getparameters().put('displayField', 'Order_Line_Description__c');
		apexpages.currentpage().getparameters().put('sortField', 'Sort_Order__c');
        
        SortController sortController = new SortController();
        List<String> arr = new List<String>();
        arr.add(sortController.lineItems[0].get('Order_Line_Description__c')+'|'+sortController.lineItems[0].Id+'|0');
        sortController.selectedItemsString = JSON.serialize(arr);
        sortController.save();
        Test.stopTest();
	}

}