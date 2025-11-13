@isTest
public class ProductTriggerHandlerTest {
	@isTest
	public static void TestGenerateInvoice() {
        Gauge_Thickness__c gauge = new Gauge_Thickness__c();
        gauge.name = '12 GA';
        gauge.Thickness_In_Inch__c = .0800;
        insert gauge;
		Material__c mat = new Material__c();
        mat.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByDeveloperName().get('Coil').getRecordTypeId();
        mat.Product_is_Active__c = true;
        mat.Coil_Gauge__c = '12 GA';
        mat.Coil_Width__c = '16.000';
        insert new List<Material__c> { mat }; 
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
		Product2 prod3 = new Product2();
        prod3.Name = 'Test983745';
        prod3.IsActive = true;
        prod3.Family = 'SERVICES';
        prod3.Sub_Family_1__c = 'FREIGHT';
        prod3.Material_Record_Type__c = 'Not Applicable';
        prod3.QuantityUnitOfMeasure = 'Each';
        insert new List<product2> { prod1, prod2, prod3 };
        Product2 prodCheck = [SELECT id, Weight_per_UM__c FROM Product2 Where Id = : prod1.id];
        // gauge.Thickness_In_Inch__c * 40.8 * (Double.valueOf(mat.Coil_Width__c) / 12)
        System.assertEquals(4.3520, prodCheck.Weight_per_UM__c);
        Product2 prodCheck2 = [SELECT id, Weight_per_UM__c FROM Product2 Where Id = : prod2.id];
        // gauge.Thickness_In_Inch__c * 40.8 * ( prod2.Trim_Girth__c / 12)
        System.assertEquals(0.029376, prodCheck2.Weight_per_UM__c);
    }
}