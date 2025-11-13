/*
Created date :- 19-05-2022
*/
@isTest
public class PackagingSlipTriggerHandlerTest {
    
    @isTest
    public static void insertRecord() {
        Contact contactRecord = new Contact();
        contactRecord.LastName = 'Test897233';
        contactRecord.Email = 'test@test.com';
        insert contactRecord;    
        
        Account accountRecord = new Account();
        accountRecord.Name = 'Test932623';
        accountRecord.Terms__c = 'Net 30 Days';
        accountRecord.Email__c = 'test873682@test.com';
        accountRecord.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer').getRecordTypeId();
        accountRecord.Default_Bill_to_Contact__c = contactRecord.Id;
        insert accountRecord;
        
        Material__c mat = new Material__c();
        mat.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        mat.Product_is_Active__c = true;
        insert new List<Material__c> { mat }; 
        
        Product2 product2Record = new Product2();
        product2Record.Name = 'Test983743';
        product2Record.IsActive = true;
        product2Record.Family = 'PANEL';
        product2Record.Sub_Family_1__c = 'OTHER';
        product2Record.Material_Record_Type__c = 'MANUFACTURED';
        product2Record.QuantityUnitOfMeasure = 'Each';
        product2Record.Raw_Material_Assigned__c = mat.id;
        INSERT product2Record;
        
        
        Order orderRecord = new Order();
        orderRecord.AccountId = accountRecord.Id;
        orderRecord.Payment_Terms__c = 'Net 30 Days';
        orderRecord.EffectiveDate = Date.today().addDays(-1);
        orderRecord.Status = 'Created';
        orderRecord.BillToContactId = contactRecord.Id;
        orderRecord.Bill_To_CC_Emails__c ='test2@test.com';
        orderRecord.valCustomerPickupWillCall__c = true;
        INSERT orderRecord;
        
        Order_Line_Item__c orderLineItemRecord = new Order_Line_Item__c();
        orderLineItemRecord.Order__c = orderRecord.Id;
        orderLineItemRecord.ProductID__c = product2Record.Id;       
        orderLineItemRecord.Sales_Price__c = 100;
        orderLineItemRecord.Qty_Ordered__c = 5;
        orderLineItemRecord.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        orderLineItemRecord.Order_Line_WO_Status__c = 'Pending Work Order';
        INSERT orderLineItemRecord;
        
        Packing_Slip__c packingSlipRecord = new Packing_Slip__c();
        packingSlipRecord.Order__c = orderRecord.id;
        packingSlipRecord.Signature_Date__c = orderRecord.Signature_Date__c;
        packingSlipRecord.Signature__c = orderRecord.Most_Recent_Signature__c;
        packingSlipRecord.Signer_Name__c = orderRecord.Signature_Name__c;
        INSERT packingSlipRecord;
        
        UPDATE orderRecord;
        UPDATE packingSlipRecord;
    }
    
}