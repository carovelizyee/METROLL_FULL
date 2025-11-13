@isTest
public class CreateUnavailabilityControllerTest {
    
    @isTest
    public static void createUnavailabilityOperatorTest() {
        Map <String,Schema.RecordTypeInfo> recordTypeMap = Unavailability__c.sObjectType.getDescribe().getRecordTypeInfosByName();
        Unavailability__c newUnavailability = new Unavailability__c();
        Operator__c operator = new Operator__c();
        operator.Name = 'Name';
        operator.Password__c = '1234';
        operator.Day_of_week__c = 'M-F';
        operator.Work_Time__c = 'Normal - Day';
        operator.Lunch_break__c	= '15 min - twice/day';
        operator.UserName__c = 'username';
        insert operator;
        Machine__c machine = new Machine__c();
        machine.Name = 'Machine';
        machine.Minimum_No_Operators__c = 2;
        machine.Maximum_No_Operators__c = 5;
        machine.Color__c = '#FFFFFF';
        machine.DaysToBeDone__c = 5;
        machine.Time_to_Repair__c = 3;
        machine.Location__c = 'Building A';
        insert machine;
        /*if(recordTypeMap.containsKey('Operator')) {
            newUnavailability.RecordTypeId = recordTypeMap.get('Operator').getRecordTypeId();
            newUnavailability.Operator__c = operator.Id;
            newUnavailability.StartTime__c = Datetime.newInstance(2023, 1, 28, 12, 0, 0);
            newUnavailability.EndTime__c = Datetime.newInstance(2023, 1, 28, 21, 0, 0);
        } else {
            newUnavailability.RecordTypeId = recordTypeMap.get('Machine').getRecordTypeId();
            newUnavailability.Operator__c = machine.Id;
            newUnavailability.StartTime__c = Datetime.newInstance(2023, 1, 28, 12, 0, 0);
            newUnavailability.EndTime__c = Datetime.newInstance(2023, 1, 28, 21, 0, 0);
        }*/
        newUnavailability.Operator__c = operator.Id;
        newUnavailability.StartTime__c = Datetime.newInstance(2023, 1, 28, 12, 0, 0);
        newUnavailability.EndTime__c = Datetime.newInstance(2023, 1, 28, 21, 0, 0);
        System.debug('unavailability: ' + newUnavailability);
        System.debug(recordTypeMap.get('Operator').getName());
        Test.startTest();
        Unavailability__c u = CreateUnavailabilityController.createUnavailability(newUnavailability, recordTypeMap.get('Operator').getName());
        System.assert(u != null, 'Should not be empty');
        Test.stopTest();
    }
    
    @isTest
    public static void createUnavailabilityMachineTest() {
        Map <String,Schema.RecordTypeInfo> recordTypeMap = Unavailability__c.sObjectType.getDescribe().getRecordTypeInfosByName();
        Unavailability__c newUnavailability = new Unavailability__c();
        Machine__c machine = new Machine__c();
        machine.Name = 'Machine';
        machine.Minimum_No_Operators__c = 2;
        machine.Maximum_No_Operators__c = 5;
        machine.Color__c = '#FFFFFF';
        machine.DaysToBeDone__c = 5;
        machine.Time_to_Repair__c = 3;
        machine.Location__c = 'Building A';
        insert machine;
        /*if(recordTypeMap.containsKey('Operator')) {
            newUnavailability.RecordTypeId = recordTypeMap.get('Operator').getRecordTypeId();
            newUnavailability.Operator__c = operator.Id;
            newUnavailability.StartTime__c = Datetime.newInstance(2023, 1, 28, 12, 0, 0);
            newUnavailability.EndTime__c = Datetime.newInstance(2023, 1, 28, 21, 0, 0);
        } else {
            newUnavailability.RecordTypeId = recordTypeMap.get('Machine').getRecordTypeId();
            newUnavailability.Operator__c = machine.Id;
            newUnavailability.StartTime__c = Datetime.newInstance(2023, 1, 28, 12, 0, 0);
            newUnavailability.EndTime__c = Datetime.newInstance(2023, 1, 28, 21, 0, 0);
        }*/
        newUnavailability.Machine__c = machine.Id;
        newUnavailability.StartTime__c = Datetime.newInstance(2023, 1, 28, 12, 0, 0);
        newUnavailability.EndTime__c = Datetime.newInstance(2023, 1, 28, 21, 0, 0);
        System.debug('unavailability: ' + newUnavailability);
        System.debug(recordTypeMap.get('Machine').getName());
        Test.startTest();
        Unavailability__c u = CreateUnavailabilityController.createUnavailability(newUnavailability, recordTypeMap.get('Machine').getName());
        System.assert(u != null, 'Should not be empty');
        Test.stopTest();
    }
    
    @isTest
    public static void createUnavailabilityExceptionTest() {
        Map <String,Schema.RecordTypeInfo> recordTypeMap = Unavailability__c.sObjectType.getDescribe().getRecordTypeInfosByName();
        Unavailability__c newUnavailability = new Unavailability__c();
        Machine__c machine = new Machine__c();
        machine.Name = 'Machine';
        machine.Minimum_No_Operators__c = 2;
        machine.Maximum_No_Operators__c = 5;
        machine.Color__c = '#FFFFFF';
        machine.DaysToBeDone__c = 5;
        machine.Time_to_Repair__c = 3;
        machine.Location__c = 'Building A';
        insert machine;
        newUnavailability.Machine__c = machine.Id;
        newUnavailability.StartTime__c = Datetime.newInstance(2023, 1, 28, 12, 0, 0);
        //newUnavailability.EndTime__c = Datetime.newInstance(2023, 1, 28, 21, 0, 0);
        Boolean exceptionOccurred = false;
        Test.startTest();
        try{
            Unavailability__c u = CreateUnavailabilityController.createUnavailability(newUnavailability, recordTypeMap.get('Machine').getName());
        } catch (Exception e) {
            exceptionOccurred = true;
        }    
        System.assert(exceptionOccurred, 'An Exception was not thrown');
        Test.stopTest();
    }
    
    @isTest
    public static void getRecordTypeIdByNameTest() {
        Map <String,Schema.RecordTypeInfo> recordTypeMap = Unavailability__c.sObjectType.getDescribe().getRecordTypeInfosByName();
        Test.startTest();
        Id recordId = CreateUnavailabilityController.getRecordTypeIdByName(recordTypeMap.get('Machine').getName());
        System.assert(recordId != null, 'Should not be null');
        Test.stopTest();
    }
}