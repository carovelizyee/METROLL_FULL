@isTest
public class UpdateProductPricesTest {
    
    @isTest
    public static void Testf01() {
        
        Metroll_Pricing_Formulas__c mpf = new Metroll_Pricing_Formulas__c();
        mpf.Coil_Cost_Per_LF__c = 2.00;
        mpf.Formula_Type__c = 'F01 - $/(1-T%)';
        mpf.Official_Date_Updated__c = System.today();
        mpf.Product_Base_Cost__c = 3.00;
        mpf.T0_Markup_Percentage__c = .2;
        mpf.T1_Markup_Percentage__c = .3;
        mpf.T2_Markup_Percentage__c = .4;
        mpf.T3_Markup_Percentage__c = .5;
        mpf.T4_Markup_Percentage__c = .6;
        insert mpf;
        
        Product2 prod = new Product2();
        prod.Name = 'Test834743';
        prod.IsActive = true;
        prod.Metroll_Pricing_Formula__c = mpf.id;
        insert prod;
        
        Test.startTest();
        
        UpdateProductPrices ctrl = new UpdateProductPrices(new ApexPages.StandardController(mpf));
        ctrl.getProducts();
        
        Test.stopTest();
    }
    @isTest
    public static void Testf02() {
        final ID purlin = Schema.SObjectType.Metroll_Pricing_Formulas__c.getRecordTypeInfosByName().get('Master Purlin Price List').getRecordTypeId();
        Metroll_Pricing_Formulas__c mpf = new Metroll_Pricing_Formulas__c();
        mpf.Coil_Cost_Per_LF__c = 2.00;
        mpf.RecordTypeID = purlin;
        mpf.Formula_Type__c = 'F02 - z * $/(1-T%)';
        mpf.Official_Date_Updated__c = System.today();
        mpf.Product_Base_Cost__c = 3.00;
        mpf.T0_Markup_Percentage__c = .2;
        mpf.T1_Markup_Percentage__c = .3;
        mpf.T2_Markup_Percentage__c = .4;
        mpf.T3_Markup_Percentage__c = .5;
        mpf.T4_Markup_Percentage__c = .6;
        mpf.valCoilWidth__c = 3;
        mpf.trim_cst_length_adder_greater__c = .2;
        mpf.trim_cst_length_adder_lessthan__c = .25;
        insert mpf;
        
        Product2 prod = new Product2();
        prod.Name = 'Test834743';
        prod.IsActive = true;
        prod.Metroll_Pricing_Formula__c = mpf.id;
        prod.Weight_per_UM__c = 22;
        prod.Trim_Girth__c = 19;
        prod.LF_Per_Fixed_Length_Piece__c = 5;
        insert prod;
        
        Test.startTest();
        
        UpdateProductPrices ctrl = new UpdateProductPrices(new ApexPages.StandardController(mpf));
        ctrl.getProducts();
        
        Test.stopTest();
    }
    @isTest
    public static void Testf03() {
        final ID trim = Schema.SObjectType.Metroll_Pricing_Formulas__c.getRecordTypeInfosByName().get('Master Trim Price List').getRecordTypeId();
        Metroll_Pricing_Formulas__c mpf = new Metroll_Pricing_Formulas__c();
        mpf.Coil_Cost_Per_LF__c = 2.00;
        mpf.RecordTypeID = trim;
        mpf.Formula_Type__c = '	F03 - Metroll Trims';
        mpf.Official_Date_Updated__c = System.today();
        mpf.Product_Base_Cost__c = 3.00;
        mpf.T0_Markup_Percentage__c = .2;
        mpf.T1_Markup_Percentage__c = .3;
        mpf.T2_Markup_Percentage__c = .4;
        mpf.T3_Markup_Percentage__c = .5;
        mpf.T4_Markup_Percentage__c = .6;
        mpf.valCoilWidth__c = 3;
        mpf.trim_cst_length_adder_greater__c = .2;
        mpf.trim_cst_length_adder_lessthan__c = .25;
        insert mpf;
        
        Product2 prod = new Product2();
        prod.Name = 'Test834743';
        prod.IsActive = true;
        prod.Metroll_Pricing_Formula__c = mpf.id;
        //prod.Mother_Weight_LB_Purlin__c = 22;
        prod.Trim_Girth__c = 19;
        prod.LF_Per_Fixed_Length_Piece__c = 5;
        prod.Trim_Pricing_Formula_Custom_Length__c = true;
        insert prod;
        Product2 prod2 = new Product2();
        prod2.Name = 'Test8347432';
        prod2.IsActive = true;
        prod2.Metroll_Pricing_Formula__c = mpf.id;
        //prod2.Mother_Weight_LB_Purlin__c = 22;
        prod2.Trim_Girth__c = 19;
        prod2.LF_Per_Fixed_Length_Piece__c = 5;
        prod2.Trim_Pricing_Formula_Custom_Length__c = false;
        insert prod2;
        Product2 prod3 = new Product2();
        prod3.Name = 'Test8347433';
        prod3.IsActive = true;
        prod3.Metroll_Pricing_Formula__c = mpf.id;
        //prod3.Mother_Weight_LB_Purlin__c = 22;
        prod3.Trim_Girth__c = 21;
        prod3.LF_Per_Fixed_Length_Piece__c = 5;
        prod3.Trim_Pricing_Formula_Custom_Length__c = true;
        insert prod3;
        
        Test.startTest();
        
        UpdateProductPrices ctrl = new UpdateProductPrices(new ApexPages.StandardController(mpf));
        ctrl.getProducts();
        
        Test.stopTest();
    }
    @isTest
    public static void Testf04() {
        final ID Bdeck = Schema.SObjectType.Metroll_Pricing_Formulas__c.getRecordTypeInfosByName().get('B-Deck').getRecordTypeId();
        Metroll_Pricing_Formulas__c mpf = new Metroll_Pricing_Formulas__c();
        mpf.Coil_Cost_Per_LF__c = 2.00;
        mpf.RecordTypeID = Bdeck;
        mpf.Formula_Type__c = 'F04 - (y * $)/(1-T%)';
        mpf.Official_Date_Updated__c = System.today();
        mpf.Product_Base_Cost__c = 3.00;
        mpf.T0_Markup_Percentage__c = .2;
        mpf.T1_Markup_Percentage__c = .3;
        mpf.T2_Markup_Percentage__c = .4;
        mpf.T3_Markup_Percentage__c = .5;
        mpf.T4_Markup_Percentage__c = .6;
        mpf.valCoilWidth__c = 3;
        mpf.trim_cst_length_adder_greater__c = .2;
        mpf.trim_cst_length_adder_lessthan__c = .25;
        insert mpf;
        
        Product2 prod = new Product2();
        prod.Name = 'Test834743';
        prod.IsActive = true;
        prod.Metroll_Pricing_Formula__c = mpf.id;
        //prod.Mother_Weight_LB_Purlin__c = 22;
        prod.Trim_Girth__c = 19;
        prod.LF_Per_Fixed_Length_Piece__c = 5;
        insert prod;
        
        Test.startTest();
        
        UpdateProductPrices ctrl = new UpdateProductPrices(new ApexPages.StandardController(mpf));
        ctrl.getProducts();
        
        Test.stopTest();
    }
    
    
}