@isTest
public class CreateUnavailabilityPageControllerTest {
    
    @isTest
    public static void createPageControllerMachineTest() {
        Machine__c machine = new Machine__c();
        machine.Name = 'Machine';
        machine.Minimum_No_Operators__c = 2;
        machine.Maximum_No_Operators__c = 5;
        machine.Color__c = '#FFFFFF';
        machine.DaysToBeDone__c = 5;
        machine.Time_to_Repair__c = 3;
        machine.Location__c = 'Building A';
        insert machine;
        PageReference pageRef = Page.createMachineUnavailabilityPage;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('Id', String.valueOf(machine.Id));
     	ApexPages.StandardController sc = new ApexPages.StandardController(machine);
     	CreateUnavailabilityPageController test = new CreateUnavailabilityPageController(sc);
    }
    
    @isTest
    public static void createPageControllerOperatorTest() {
        Operator__c operator = new Operator__c();
        operator.Name = 'Name';
        operator.Password__c = '1234';
        operator.Day_of_week__c = 'M-F';
        operator.Work_Time__c = 'Normal - Day';
        operator.Lunch_break__c	= '15 min - twice/day';
        operator.UserName__c = 'username';
        insert operator;
        PageReference pageRef = Page.createOperatorUnavailabilityPage;
        Test.setCurrentPage(pageRef);
        pageRef.getParameters().put('Id', String.valueOf(operator.Id));
     	ApexPages.StandardController sc = new ApexPages.StandardController(operator);
     	CreateUnavailabilityPageController test = new CreateUnavailabilityPageController(sc);
    }
}