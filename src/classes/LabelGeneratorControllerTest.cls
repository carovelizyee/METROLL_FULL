@isTest(SeeAllData=true)
public class LabelGeneratorControllerTest {
    private static testMethod void test() {

        Coil_Inventory__c coil = [SELECT Id FROM Coil_Inventory__c LIMIT 1];

        Test.startTest();
        Test.setCurrentPage(Page.LabelGenerator);
        
        apexpages.currentpage().getparameters().put('id', coil.Id);
        apexpages.currentpage().getparameters().put('numPages', '3');

        LabelGeneratorController lg = new LabelGeneratorController();

        system.assertEquals(lg.recordId, coil.Id);

        Test.stopTest();
    }

}