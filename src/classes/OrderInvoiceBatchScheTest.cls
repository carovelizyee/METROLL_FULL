@isTest
public class OrderInvoiceBatchScheTest {
    @isTest
    public static void Test_Invoicing() {
        Gauge_Thickness__c gauge = new Gauge_Thickness__c();
        gauge.name = '12 GA';
        gauge.Thickness_In_Inch__c = .0800;
        insert gauge;
        Material__c mat = new Material__c();
        mat.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        mat.Product_is_Active__c = true;
        mat.Coil_Gauge__c = '12 GA';
        mat.Coil_Width__c = '16.000';
        insert new List<Material__c>{
                mat
        };
        // Data setup
        Product2 prod1 = new Product2();
        prod1.Name = 'Test983743';
        prod1.IsActive = true;
        prod1.Family = 'PANEL';
        prod1.Sub_Family_1__c = 'OTHER';
        prod1.Material_Record_Type__c = 'MANUFACTURED';
        prod1.QuantityUnitOfMeasure = 'Each';
        prod1.Raw_Material_Assigned__c = mat.id;
        Product2 prod2 = new Product2();
        prod2.Name = 'Test983744';
        prod2.IsActive = true;
        prod2.Family = 'PANEL';
        prod2.Sub_Family_1__c = 'OTHER';
        prod2.Material_Record_Type__c = 'MANUFACTURED';
        prod2.QuantityUnitOfMeasure = 'Each';
        prod2.Raw_Material_Assigned__c = mat.id;
        prod2.Trim_Girth__c = 0.108;
        prod2.Work_Order_Attachment_Required__c = true;
        Product2 prod3 = new Product2();
        prod3.Name = 'Test983745';
        prod3.IsActive = true;
        prod3.Family = 'SERVICES';
        prod3.Sub_Family_1__c = 'FREIGHT';
        prod3.Material_Record_Type__c = 'Not Applicable';
        prod3.QuantityUnitOfMeasure = 'Each';
        insert new List<product2>{
                prod1, prod2, prod3
        };
        Material__c mat1 = new Material__c();
        mat1.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        //mat1.Product_Catalog_Name__c = prod1.Id;
        mat1.Product_is_Active__c = true;
        Material__c mat2 = new Material__c();
        mat2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        mat2.Product_Catalog_Name__c = prod2.Id;
        mat2.Product_is_Active__c = true;
        insert new List<Material__c>{
                mat1, mat2
        };


        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = a.id;
        insert cnt;
        Account a = new Account();
        a.Name = 'Test982632';
        a.Email__c = 'test873682@test.com';
        a.Default_Bill_to_Contact__c = cnt.Id;
        insert a;
        Order o = new Order();
        o.AccountId = a.Id;
        o.EffectiveDate = Date.today();
        o.Status = 'Draft';
        o.valCustomerPickupWillCall__c = true;
        o.Disable_Automatic_Line_Sorting__c = false;
        o.Order_Due_Date__c = System.today().addDays(-16);
        insert o;

        WorkOrder__c wo = new WorkOrder__c();
        wo.RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByDeveloperName().get('Manufactured').getRecordTypeId();
        wo.Order_No_SF__c = o.Id;
        wo.Product_to_Manufacture__c = mat2.Id;
        wo.Status__c = 'New';
        wo.Customer_Account__c = a.Id;
        wo.Priority__c = 'Medium';
        insert wo;

        Order_Line_Item__c oli11 = new Order_Line_Item__c();
        oli11.Order__c = o.Id;
        oli11.ProductID__c = prod1.Id;
        oli11.Length_Feet__c = 20;

        Order_Line_Item__c oli12 = new Order_Line_Item__c();
        oli12.Order__c = o.Id;
        oli12.ProductID__c = prod1.Id;
        oli12.Length_Feet__c = 10;

        Order_Line_Item__c oli21 = new Order_Line_Item__c();
        oli21.Order__c = o.Id;
        oli21.ProductID__c = prod2.Id;
        oli21.Qty_Ordered__c = 20;
        oli21.Work_Order_Number__c = wo.id;
        oli21.valMaterialID__c = mat2.id;
        Order_Line_Item__c oli22 = new Order_Line_Item__c();
        oli22.Order__c = o.Id;
        oli22.ProductID__c = prod2.Id;
        oli22.Qty_Ordered__c = 10;
        oli22.Work_Order_Number__c = wo.id;
        oli22.valMaterialID__c = mat2.id;
        Test.startTest();
        insert new List<Order_Line_Item__c>{
                oli11, oli12, oli21, oli22
        };

        Packing_Slip__c packSlip = new Packing_Slip__c();
        packSlip.Order__c = o.id;
        packSlip.Signature_Date__c = o.Signature_Date__c;
        packSlip.Signature__c = o.Most_Recent_Signature__c;
        packSlip.Signer_Name__c = o.Signature_Name__c;
        insert packSlip;

        Bundle__c bundle = new Bundle__c();
        bundle.Picked_Up__c = true;
        bundle.Is_Scanned__c = true;
        bundle.Packing_Slip__c = packSlip.id;
        bundle.Order__c = o.id;
        insert bundle;

        Bundle_Line_Item__c bli = new Bundle_Line_Item__c();
        bli.Order_Line_Item__c = oli21.Id;
        bli.Bundle__c = bundle.Id;
        bli.Quantity__c = 20;
        insert bli;

        o.Status = 'Completed';
        update o;

        // Run the code
        OrderInvoiceBatchSche.scheduleMe();
        OrderInvoiceBatchSche batchSche = new OrderInvoiceBatchSche();
        Map<String, String> issues = new Map<String, String>();
        issues.put('test', 'test');
        batchSche.sendEmailwithIssues(issues);
        batchSche.sendEmailwithIssues2(issues);

        Test.stopTest();

    }

}