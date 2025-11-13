@isTest
public with sharing class ProductionScheduleControllerTest {
    @testSetup static void initTestData() {
       TestDataFactory.initTestData();
    }


    @isTest
    public static void initDataTest() {
        List<Id> operatorIds = new List<Id>();
        Test.startTest();
        ProductionScheduleController.DataResult initResult1 = ProductionScheduleController.initData(operatorIds, 'Today');
        Test.stopTest();
        System.assert(initResult1 != null);
        /*List<Operator__c> operators = [SELECT Id FROM Operator__c];
        if(!operators.isEmpty()) operatorIds.add(operators[0].Id);
        ProductionScheduleController.DataResult initResult2 = ProductionScheduleController.initData(operatorIds, 'Today');
        System.assert(initResult2 != null);*/
    }

    @isTest
    public static void checkOperatorRoleTest(){
        Boolean result = ProductionScheduleController.checkOperatorRole();
        System.assert(!result);
    }

    @isTest
    public static void getOperatorByCredentialsTest() {
        Test.startTest();
        List<Operator__c> operator = [SELECT Id, UserName__c, Password__c FROM Operator__c];
        
        String operatorId = ProductionScheduleController.getOperatorByCredentials(operator[0].UserName__c, operator[0].Password__c);
        Test.stopTest();
        System.assertEquals(operator[0].Id, operatorId);
    }

    @isTest 
    public static void validateCoilTest() {
        Test.startTest();
        List<Coil_Usage__c> coils = [SELECT Id FROM Coil_Usage__c];
        String result = '';
        if(!coils.isEmpty()) {
            result = ProductionScheduleController.validateCoil(coils[0].Id);
            
        }
        Test.stopTest();
        System.assertEquals('success', result);
    }

    @isTest
    public static void validateWorkOrderTest() {
        Test.startTest();
        List<WorkOrder__c> wo = [SELECT Id FROM WorkOrder__c];
        String result = '';
        if(!wo.isEmpty()) {
            result = ProductionScheduleController.validateWorkOrder(true,true,true,true,true, wo[0].Id, true, true);

           
        }
        Test.stopTest();
        System.assertEquals('success', result);
    }

    @isTest
    public static void getOrderDetailsTest() {
        ProductionScheduleController.OrderDetails result  = new ProductionScheduleController.OrderDetails();
        Test.startTest();
        List<WorkOrder__c> wo = [SELECT Id FROM WorkOrder__c];
        if(!wo.isEmpty()) {
            result = ProductionScheduleController.getOrderDetails(wo[0].Id);
        }
        Test.stopTest();
        System.assert(result != null);
       
    }

    @isTest
    public static void getSchedulingByIdTest() {
        List<Scheduling__c> resultLst = new List<Scheduling__c>();
        Test.startTest();
        List<Scheduling__c> scheduling = [SELECT Id  FROM Scheduling__c];
        if(!scheduling.isEmpty()) {
            resultLst.add(ProductionScheduleController.getSchedulingById(scheduling[0].Id));
            
        }
        Test.stopTest();
        System.assert(!resultLst.isEmpty());
    }


    
}