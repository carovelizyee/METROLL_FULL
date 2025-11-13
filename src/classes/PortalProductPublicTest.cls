@isTest
public class PortalProductPublicTest {
    
    @isTest
    public static void Test1(){

        // Data setup
        Product2 prod2 = new Product2();
        prod2.Name = 'COVERSHEET:MFG';
        prod2.IsActive = true;
        prod2.Family='COIL';
        prod2.Allowed_to_Purchase_on_the_Portal__c = true;
        insert prod2;

        Clearance_Product__c ClearanceProduct = new Clearance_Product__c();
        Schema.SObjectType.Clearance_Product__c.getRecordTypeInfosByName().get('Finished Product').getRecordTypeId();
        ClearanceProduct.Approved_for_Portal__c = true;
        ClearanceProduct.Coil_Color__c = 'BM Brown';
        ClearanceProduct.Coil_Gauge__c = '12 GA';
        ClearanceProduct.Coil_Grade__c = '50 GR';
        ClearanceProduct.Coil_Paint_System__c ='PVDF';
        INSERT ClearanceProduct;

        Clearance_Coil_to_Products__c ClearanceCoiltoProducts = new Clearance_Coil_to_Products__c();
        ClearanceCoiltoProducts.Clearance_Product__c = ClearanceProduct.Id;
        ClearanceCoiltoProducts.Name = 'test product';
        INSERT ClearanceCoiltoProducts;

        Test.startTest();

        PortalProductPublic.FilteredProduct x1 = PortalProductPublic.getProductDetails(prod2.Id, ClearanceProduct.id, false);
        PortalProductPublic.FilteredProduct x2 = PortalProductPublic.getProductDetails(prod2.Id, ClearanceCoiltoProducts.id, false);
        
        Portal_Product__mdt x3 = PortalProductPublic.getProductsURL('PBR');

        Test.stopTest();

    }
}