@isTest
public class SchedulingTriggerHandlerTest {
    @isTest
    public static void Test_delete() {
        Operator__c operator = new Operator__c();
        operator.Name = 'Name';
        operator.Password__c = '1234';
        operator.Day_of_week__c = 'M-F';
        operator.Work_Time__c = 'Normal_Day';
        operator.Lunch_break__c	= '15 min - twice/day';
        operator.UserName__c = 'username';
        operator.Is_Active__c = true;
        insert operator;

        Contact cnt = new Contact();
        cnt.LastName = 'Test897233';
        cnt.Email = 'test@test.com';
        //cnt.AccountId = a.id;
        insert cnt;
        Account account = new Account();
        account.Name = 'test';
        account.Email__c = 'test873682@test.com';
        account.Default_Bill_to_Contact__c = cnt.Id;
        insert account;
        
        Order order = new Order();
        order.AccountId = account.Id;
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
        insert order;

        Product2 prod = new Product2();
        prod.Name = 'Test834743';
        prod.IsActive = true;
        insert prod;

        Material__c material = new Material__c();
	    material.Name = 'test';
	    material.Coil_Gauge__c = '16 GA';
	    material.Coil_Width__c = '10.500';
	    material.Coil_Paint_System__c = 'Polyester';
	    material.Coil_Color__c = 'Economy Light Beige';
	    material.Coil_Grade__c = '30 GR';
	    material.Coil_Substrate__c = 'Aluminium';
	    material.Coil_Speciality_Finish__c = 'Embossed';
	    insert material;
	    
	    Material__c material2 = new Material__c();
	    material2.RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        material2.Name = 'test2';
        material2.Product_Catalog_Name__c = prod.Id;
        insert material2;

        Machine__c machine = new Machine__c();
        machine.Name = 'Bradbury Panther Club Slitter';
        machine.Minimum_No_Operators__c = 1;
        machine.Maximum_No_Operators__c = 2;
        machine.Color__c = '#FFFFFF';
        machine.DaysToBeDone__c = 5;
        machine.Time_to_Repair__c = 3;
        machine.Location__c = 'Building A';
        insert machine;

        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Slitter_Time__c = Time.newInstance(4, 3, 2, 1);
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.Id;
        testWo1.Work_Order_Total_Linear_Ft__c = 20;
        testWo1.Machine__c = '13\' Bradbury Folder';
        insert testWo1;

        Machine_Required_Skill__c machineRS = new Machine_Required_Skill__c();
        machineRS.Machine__c = machine.id;
        machineRS.Number__c ='1';
        machineRS.Points__c = 1;
        machineRS.Type__c = 'Ideal';
        insert machineRS;

        Machine_Required_Skill__c machineRS1 = new Machine_Required_Skill__c();
        machineRS1.Machine__c = machine.id;
        machineRS1.Number__c ='2';
        machineRS1.Points__c = 2;
        machineRS1.Type__c = 'Ideal';
        insert machineRS1;

        Machine_Required_Skill__c machineRS2 = new Machine_Required_Skill__c();
        machineRS2.Machine__c = machine.id;
        machineRS2.Number__c ='2';
        machineRS2.Points__c = 3;
        machineRS2.Type__c = 'Minimum';
        insert machineRS2;


        Machine_Preferred_Operator__c machineOperator = new Machine_Preferred_Operator__c();
        machineOperator.Number__c = '1';
        machineOperator.Operator__c = operator.Id;
        machineOperator.Machine__c = machine.Id;
        insert machineOperator;

        Machine_Preferred_Operator__c machineOperator1 = new Machine_Preferred_Operator__c();
        machineOperator1.Number__c = '1';
        machineOperator1.Operator__c = operator.Id;
        machineOperator1.Machine__c = machine.Id;
        insert machineOperator1;

        Operator__c operator1 = new Operator__c(
            Is_Active__c = true,
            Name = 'operator1',
            UserName__c = 'testoperator1',
            Password__c = '123',
            Work_Time__c = 'Normal - Day',
            Lunch_break__c = '15 min - twice/day',
            Day_of_week__c = 'M-F'
        );
        insert operator1;

        Scheduling__c scheduling1 = new Scheduling__c(
            Operator__c = operator.Id,
            WorkOrder__c = testWo1.Id,
            Machine__c = machine.Id,
            StartTime__c = Datetime.now().addDays(3),
            EndTime__c = Datetime.now().addDays(5)
        );

        insert scheduling1;
        Scheduling__c scheduling2 = new Scheduling__c(
            Operator__c = operator1.Id,
            WorkOrder__c = testWo1.Id,
            Machine__c = machine.Id,
            StartTime__c = Datetime.now().addDays(3),
            EndTime__c = Datetime.now().addDays(5)
        );

        insert scheduling2;
        test.startTest();
        delete scheduling2;
        test.stopTest();
    }
}