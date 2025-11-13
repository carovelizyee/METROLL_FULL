/**!!!MUST HAVE TO REFACTOR!!!! */
@isTest
public class WorkOrdersWeekScheduleTest {
    @TestSetup
    public static void setup(){

    }
    @isTest
    public static void assignLunchBreaksTest(){
        Operator__c operator = new Operator__c();
        operator.Name = 'Name';
        operator.Password__c = '1234';
        operator.Day_of_week__c = 'M-F';
        operator.Work_Time__c = 'Normal_Day';
        operator.Lunch_break__c	= '15 min - twice/day';
        operator.UserName__c = 'username';
        operator.Is_Active__c = true;
        insert operator;

        insert new Overtime__c(
            Operator__c = operator.Id,
            Reason__c = 'some reason1',
            Start_Time__c = Datetime.now().addHours(1),
            End_Time__c = Datetime.now().addHours(2)
        );

        insert new Overtime__c(
            Operator__c = operator.Id,
            Reason__c = 'some reason2',
            Start_Time__c = Datetime.now().addHours(10),
            End_Time__c = Datetime.now().addHours(12)
        );

        insert new Overtime__c(
            Operator__c = operator.Id,
            Reason__c = 'some reason3',
            Start_Time__c = Datetime.now().addHours(32),
            End_Time__c = Datetime.now().addHours(34)
        );

        insert new Overtime__c(
            Operator__c = operator.Id,
            Reason__c = 'some reason4',
            Start_Time__c = Datetime.now().addHours(30),
            End_Time__c = Datetime.now().addHours(32)
        );

        Test.startTest();
        WorkOrdersWeekSchedule.assignLunchBreaks();
        Test.stopTest();

        //List<Unavailability__c> unavailabilityRecords = [SELECT Id FROM Unavailability__c];
        //System.assertEquals(15, unavailabilityRecords.size());
    }

    @isTest
    public static void assignTimeToRepairTest(){

        Operator__c operator = new Operator__c();
        operator.Name = 'Name';
        operator.Password__c = '1234';
        operator.Day_of_week__c = 'M-F';
        operator.Work_Time__c = 'Normal_Day';
        operator.Lunch_break__c	= '15 min - twice/day';
        operator.UserName__c = 'username';
        operator.Is_Active__c = true;
        insert operator;

        Machine__c machine = new Machine__c();
        machine.Name = 'Machine';
        machine.Minimum_No_Operators__c = 2;
        machine.Maximum_No_Operators__c = 5;
        machine.Color__c = '#FFFFFF';
        machine.DaysToBeDone__c = 5;
        machine.Time_to_Repair__c = 3;
        machine.Location__c = 'Building A';
        machine.Is_Active__c = true;
        insert machine;

        Machine_Preferred_Operator__c machineOperator = new Machine_Preferred_Operator__c();
        machineOperator.Number__c = '1';
        machineOperator.Operator__c = operator.Id;
        machineOperator.Machine__c = machine.Id;
        insert machineOperator;

        Test.startTest();
        WorkOrdersWeekSchedule.assignTimeToRepair();
        Test.stopTest();

        List<Scheduling__c> schedulingRecords = [SELECT Id FROM Scheduling__c];
        //System.assertEquals(1, schedulingRecords.size());
    }

    @isTest
    public static void processWorkOrderWithEmptyProdTimeTest(){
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

        Unavailability__c unavailabilityRecord = new Unavailability__c();
        unavailabilityRecord.RecordTypeId = Unavailability__c.sObjectType.getDescribe().getRecordTypeInfosByName().get('Machine').getRecordTypeId();
        unavailabilityRecord.Machine__c = machine.Id;
        unavailabilityRecord.StartTime__c = Datetime.newInstance(2023, 2, 28, 12, 0, 0);
        unavailabilityRecord.EndTime__c = Datetime.newInstance(2023, 2, 28, 21, 0, 0);
        insert unavailabilityRecord;

        Unavailability__c unavailabilityRecord2 = new Unavailability__c();
        unavailabilityRecord2.RecordTypeId = Unavailability__c.sObjectType.getDescribe().getRecordTypeInfosByName().get('Operator').getRecordTypeId();
        unavailabilityRecord2.Operator__c = operator.Id;
        unavailabilityRecord2.StartTime__c = Datetime.newInstance(2023, 2, 28, 12, 0, 0);
        unavailabilityRecord2.EndTime__c = Datetime.newInstance(2023, 2, 28, 21, 0, 0);
        insert unavailabilityRecord2;

        Scheduling__c scheduling1 = new Scheduling__c(
            Operator__c = operator.Id,
            WorkOrder__c = testWo1.Id,
            Machine__c = machine.Id,
            StartTime__c = Datetime.now().addDays(3),
            EndTime__c = Datetime.now().addDays(5)
        );

        insert scheduling1;

        Operator_Skill__c operatorsSkill = new Operator_Skill__c();
        operatorsSkill.Machine__c = machine.Id;
        operatorsSkill.Operator__c = operator.Id;
        operatorsSkill.Points__c = 1;
        operatorsSkill.Priority__c = 1;
        insert operatorsSkill;
        
        Overtime__c OT = new Overtime__c();
        OT.Operator__c = operator.Id;
        OT.End_Time__c = Datetime.now().addhours(1);
        OT.Start_Time__c = Datetime.now().addhours(-1);
        insert OT;
        

        Test.startTest();

        WorkOrdersWeekSchedule.processWorkOrder(testWo1, true, testWo1.Machine__c, null);
        testWo1.Slitting_Time__c = Time.newInstance(0, 0, 0, 0);
        update testWo1;
        WorkOrdersWeekSchedule.processWorkOrder(testWo1, false, testWo1.Machine__c, null);
        Test.stopTest();

        System.assertEquals(true, [SELECT Id FROM Scheduling__c].size() > 0);
    }

    @isTest
    public static void processWorkOrderWithEmptySlitterTimeTest(){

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
        machine.Name = 'PBR Roll Former';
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
        testWo1.Production_Time_In_Minutes__c = 43;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.Id;
        testWo1.Machine__c = machine.Name;
        testWo1.Work_Order_Total_Linear_Ft__c = 20;
        testWo1.Work_Order_Due_Date__c = Date.today().addDays(3);
        testWo1.Status__c = 'New';
        testWo1.RecordTypeId = WorkOrder__c.sObjectType.getDescribe().getRecordTypeInfosByName().get(WorkOrdersWeekSchedule.RT_MANUFACTURED).getRecordTypeId();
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

        Unavailability__c unavailabilityRecord = new Unavailability__c();
        unavailabilityRecord.RecordTypeId = Unavailability__c.sObjectType.getDescribe().getRecordTypeInfosByName().get('Machine').getRecordTypeId();
        unavailabilityRecord.Machine__c = machine.Id;
        unavailabilityRecord.StartTime__c = Datetime.newInstance(2023, 2, 28, 12, 0, 0);
        unavailabilityRecord.EndTime__c = Datetime.newInstance(2023, 2, 28, 21, 0, 0);
        insert unavailabilityRecord;

        Unavailability__c unavailabilityRecord2 = new Unavailability__c();
        unavailabilityRecord2.RecordTypeId = Unavailability__c.sObjectType.getDescribe().getRecordTypeInfosByName().get('Operator').getRecordTypeId();
        unavailabilityRecord2.Operator__c = operator.Id;
        unavailabilityRecord2.StartTime__c = Datetime.newInstance(2023, 2, 28, 12, 0, 0);
        unavailabilityRecord2.EndTime__c = Datetime.newInstance(2023, 2, 28, 21, 0, 0);
        insert unavailabilityRecord2;

        Scheduling__c scheduling1 = new Scheduling__c(
            Operator__c = operator.Id,
            WorkOrder__c = testWo1.Id,
            Machine__c = machine.Id,
            StartTime__c = Datetime.now().addDays(3),
            EndTime__c = Datetime.now().addDays(5)
        );
        insert scheduling1;

        Operator_Skill__c operatorsSkill = new Operator_Skill__c();
        operatorsSkill.Machine__c = machine.Id;
        operatorsSkill.Operator__c = operator.Id;
        operatorsSkill.Points__c = 1;
        operatorsSkill.Priority__c = 1;
        insert operatorsSkill;

        Test.startTest();
        WorkOrdersWeekSchedule.prepareWOToBeScheduled();
        WorkOrdersWeekSchedule.prepareWOToBeScheduledOneMachine('PBR Roll Former');
        WorkOrdersWeekSchedule.processWorkOrder(testWo1, true, testWo1.Machine__c, null);
        Test.stopTest();

        //System.assertEquals(true, [SELECT Id FROM Scheduling__c].size() > 0);
    }
    @isTest
    public static void processWorkOrderPreparedTest(){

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
	    material.Coil_Width__c = '50.500';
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
        machine.Name = 'EconoRib Roll Former';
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
        testWo1.Production_Time_In_Minutes__c = 43;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.Id;
        testWo1.Machine__c = machine.Name;
        testWo1.Work_Order_Total_Linear_Ft__c = 20;
        testWo1.Work_Order_Due_Date__c = Date.today().addDays(3);
        testWo1.Status__c = 'New';
        testWo1.RecordTypeId = WorkOrder__c.sObjectType.getDescribe().getRecordTypeInfosByName().get(WorkOrdersWeekSchedule.RT_MANUFACTURED).getRecordTypeId();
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



        Unavailability__c unavailabilityRecord = new Unavailability__c();
        unavailabilityRecord.RecordTypeId = Unavailability__c.sObjectType.getDescribe().getRecordTypeInfosByName().get('Machine').getRecordTypeId();
        unavailabilityRecord.Machine__c = machine.Id;
        unavailabilityRecord.StartTime__c = Datetime.newInstance(2023, 2, 28, 12, 0, 0);
        unavailabilityRecord.EndTime__c = Datetime.newInstance(2023, 2, 28, 21, 0, 0);
        insert unavailabilityRecord;

        Unavailability__c unavailabilityRecord2 = new Unavailability__c();
        unavailabilityRecord2.RecordTypeId = Unavailability__c.sObjectType.getDescribe().getRecordTypeInfosByName().get('Operator').getRecordTypeId();
        unavailabilityRecord2.Operator__c = operator.Id;
        unavailabilityRecord2.StartTime__c = Datetime.newInstance(2023, 2, 28, 12, 0, 0);
        unavailabilityRecord2.EndTime__c = Datetime.newInstance(2023, 2, 28, 21, 0, 0);
        insert unavailabilityRecord2;

        Scheduling__c scheduling1 = new Scheduling__c(
            Operator__c = operator.Id,
            WorkOrder__c = testWo1.Id,
            Machine__c = machine.Id,
            StartTime__c = Datetime.now().addDays(3),
            EndTime__c = Datetime.now().addDays(5)
        );
        insert scheduling1;

        Operator_Skill__c operatorsSkill = new Operator_Skill__c();
        operatorsSkill.Machine__c = machine.Id;
        operatorsSkill.Operator__c = operator.Id;
        operatorsSkill.Points__c = 1;
        operatorsSkill.Priority__c = 1;
        insert operatorsSkill;

        Test.startTest();
        Set<Id> woIds = new Set<Id>();
        woIds.add(testWo1.id);
        WorkOrdersWeekSchedule.getWOCoilsMap(woIds);
        WorkOrdersWeekSchedule.prepareWOToBeScheduled();
        WorkOrdersWeekSchedule.processWorkOrder(testWo1, true, testWo1.Machine__c, null);
        Test.stopTest();

        //System.assertEquals(true, [SELECT Id FROM Scheduling__c].size() > 0);
    }

    @isTest
    public static void processWorkOrderWithEmptySlitterTimeTestAndSchedulingExist(){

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
        machine.Name = 'PBR Roll Former';
        machine.Minimum_No_Operators__c = 2;
        machine.Maximum_No_Operators__c = 5;
        machine.Color__c = '#FFFFFF';
        machine.DaysToBeDone__c = 5;
        machine.Time_to_Repair__c = 3;
        machine.Location__c = 'Building A';
        insert machine;

        Machine__c machine3 = new Machine__c(
            Color__c = '#FFFFFF',
            DaysToBeDone__c = 4,
            Is_Active__c = true,
            Location__c = 'Building A',
            Maximum_No_Operators__c = 2,
            Minimum_No_Operators__c = 1,
            Name = 'PBR Machine',
            Time_to_Repair__c = 2
        );

        insert machine3;

        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Production_Time_In_Minutes__c = 122;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.Id;
        testWo1.Machine__c = machine.Name;
        testWo1.Work_Order_Total_Linear_Ft__c = 20;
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

        Unavailability__c unavailabilityRecord = new Unavailability__c();
        unavailabilityRecord.RecordTypeId = Unavailability__c.sObjectType.getDescribe().getRecordTypeInfosByName().get('Machine').getRecordTypeId();
        unavailabilityRecord.Machine__c = machine.Id;
        unavailabilityRecord.StartTime__c = Datetime.newInstance(2023, 2, 28, 12, 0, 0);
        unavailabilityRecord.EndTime__c = Datetime.newInstance(2023, 2, 28, 21, 0, 0);
        insert unavailabilityRecord;

        Unavailability__c unavailabilityRecord2 = new Unavailability__c();
        unavailabilityRecord2.RecordTypeId = Unavailability__c.sObjectType.getDescribe().getRecordTypeInfosByName().get('Operator').getRecordTypeId();
        unavailabilityRecord2.Operator__c = operator.Id;
        unavailabilityRecord2.StartTime__c = Datetime.newInstance(2023, 2, 28, 12, 0, 0);
        unavailabilityRecord2.EndTime__c = Datetime.newInstance(2023, 2, 28, 21, 0, 0);
        insert unavailabilityRecord2;

        Scheduling__c scheduling1 = new Scheduling__c(
            Operator__c = operator.Id,
            WorkOrder__c = testWo1.Id,
            Machine__c = machine.Id,
            StartTime__c = Datetime.now(),
            EndTime__c = Datetime.now().addMinutes(5)
        );
        insert scheduling1;

        Operator_Skill__c operatorsSkill = new Operator_Skill__c();
        operatorsSkill.Machine__c = machine.Id;
        operatorsSkill.Operator__c = operator.Id;
        operatorsSkill.Points__c = 1;
        operatorsSkill.Priority__c = 1;
        insert operatorsSkill;

        Test.startTest();
        WorkOrdersWeekSchedule.processWorkOrder(testWo1, true, testWo1.Machine__c, null);
        Test.stopTest();
        

        System.assertEquals(true, [SELECT Id FROM Scheduling__c].size() > 0);
    }


    @isTest
    public static void assignCoilsTest(){

        Coil_Sorting_Settings__c cs = new Coil_Sorting_Settings__c();
        cs.Is_Sort_By_Cost__c = true;
        cs.Open_Coil_Price_Percent__c = 10;
        insert cs;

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
        prod.Family = 'TRIM/FLASHING';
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

        Order_Line_Item__c or1 = new Order_Line_Item__c();
        or1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        or1.Order__c = order.Id;
        or1.Order_Line_WO_Status__c = 'Pending Work Order';
        or1.Order_Line_Description__c = '';
        or1.Qty_Ordered__c = 12;
        or1.ProductID__c = prod.Id;
        or1.Length_Feet__c = 20;       
        insert or1;

        Machine__c machine = new Machine__c();
        machine.Name = 'Bradbury Panther Club Slitter';
        machine.Minimum_No_Operators__c = 2;
        machine.Maximum_No_Operators__c = 5;
        machine.Color__c = '#FFFFFF';
        machine.DaysToBeDone__c = 5;
        machine.Time_to_Repair__c = 3;
        machine.Location__c = 'Building A';
        insert machine;

        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Production_Time_In_Minutes__c = 4321;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.Id;
        testWo1.Work_Order_Total_Linear_Ft__c = 1;
        testWo1.Machine__c = machine.Name;
        testWo1.Product_Name__c = or1.ProductID__c;
        testWo1.Is_this_a_Trim_Work_Order__c = true;
        insert testWo1;

        Coil_Inventory__c inv = new Coil_Inventory__c();
        inv.Material_Name__c = material.Id;
        inv.Coil_Used_Completely__c = false;
        inv.Estimated_Linear_Ft__c = 1000;
        inv.Coil_Weight__c = 10;
        Coil_Inventory__c inv2 = new Coil_Inventory__c();
        inv2.Material_Name__c = material.Id;
        inv2.Coil_Used_Completely__c = false;
        inv2.Estimated_Linear_Ft__c = 10000;
        inv2.Coil_Weight__c = 10;
        insert new List<Coil_Inventory__c> { inv, inv2 };

        Coil_Usage__c cu = new Coil_Usage__c();
        cu.Coil_ID__c = inv.Id;
        cu.Linear_Feet_Used__c = 100;
        cu.Employee_Name__c = Coil_Usage__c.Employee_Name__c.getDescribe().getPicklistValues()[0].getValue();
        cu.Date_of_Use__c = Date.today();
        cu.Work_Order_No__c = testWo1.id;
        
        Test.startTest();
        insert cu;
        WorkOrdersWeekSchedule.assignCoils(testWo1);
        Test.stopTest();

    }

    @isTest
    public static void calculateProductionTimeTest(){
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
        prod.Family = 'TRIM/FLASHING';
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

        Order_Line_Item__c or1 = new Order_Line_Item__c();
        or1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        or1.Order__c = order.Id;
        or1.Order_Line_WO_Status__c = 'Pending Work Order';
        or1.Order_Line_Description__c = '';
        or1.Qty_Ordered__c = 12;
        or1.valMaterialID__c = material.Id;
        or1.ProductID__c = prod.Id;
        or1.Length_Feet__c = 20;       
        insert or1;

        Machine__c machine = new Machine__c();
        machine.Name = 'Bradbury Panther Club Slitter';
        machine.Minimum_No_Operators__c = 2;
        machine.Maximum_No_Operators__c = 5;
        machine.Color__c = '#FFFFFF';
        machine.DaysToBeDone__c = 5;
        machine.Time_to_Repair__c = 3;
        machine.Location__c = 'Building A';
        insert machine;

        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Production_Time_In_Minutes__c = 4321;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.Id;
        testWo1.Work_Order_Total_Linear_Ft__c = 1;
        testWo1.Machine__c = machine.Name;
        testWo1.Product_Name__c = or1.ProductID__c;
        testWo1.Is_this_a_Trim_Work_Order__c = true;
        insert testWo1;

        Coil_Inventory__c inv = new Coil_Inventory__c();
        inv.Material_Name__c = material.Id;
        inv.Coil_Used_Completely__c = false;
        inv.Estimated_Linear_Ft__c = 1000;
        inv.Coil_Weight__c = 10;
        insert inv;

        Coil_Usage__c cu = new Coil_Usage__c();
        cu.Coil_ID__c = inv.Id;
        cu.Linear_Feet_Used__c = 100;
        cu.Employee_Name__c = Coil_Usage__c.Employee_Name__c.getDescribe().getPicklistValues()[0].getValue();
        cu.Date_of_Use__c = Date.today();
        cu.Work_Order_No__c = testWo1.id;
        
        Test.startTest();
        insert cu;
        //TODO: Uncomment the next line when the calculateProductionTime method is ready//TODO: Uncomment the next line when the calculateProductionTime method is ready
        //WorkOrdersWeekSchedule.calculateProductionTime(testWo1, testWo1.Name);
        Test.stopTest();
    }

    @isTest
    public static void checkWOWithSchedulingTest(){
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
        
        Operator__c operator = new Operator__c();
        operator.Name = 'Name';
        operator.Password__c = '1234';
        operator.Day_of_week__c = 'M-F';
        operator.Work_Time__c = 'Normal_Day';
        operator.Lunch_break__c	= '15 min - twice/day';
        operator.UserName__c = 'username';
        operator.Is_Active__c = true;
        insert operator;

        Order order = new Order();
        order.AccountId = account.Id;
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.EffectiveDate = Date.today();
        order.valCustomerPickupWillCall__c = true;
        insert order;

        Product2 prod = new Product2();
        prod.Name = 'Test834743';
        prod.Family = 'TRIM/FLASHING';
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

        Order_Line_Item__c or1 = new Order_Line_Item__c();
        or1.RecordTypeId = Schema.SObjectType.Order_Line_Item__c.getRecordTypeInfosByDeveloperName().get('QTY').getRecordTypeId();
        or1.Order__c = order.Id;
        or1.Order_Line_WO_Status__c = 'Pending Work Order';
        or1.Order_Line_Description__c = '';
        or1.Qty_Ordered__c = 12;
        or1.ProductID__c = prod.Id;
        or1.Length_Feet__c = 20;       
        insert or1;

        Machine__c machine = new Machine__c();
        machine.Name = 'Bradbury Panther Club Slitter';
        machine.Minimum_No_Operators__c = 2;
        machine.Maximum_No_Operators__c = 5;
        machine.Color__c = '#FFFFFF';
        machine.DaysToBeDone__c = 5;
        machine.Time_to_Repair__c = 3;
        machine.Location__c = 'Building A';
        insert machine;

        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Production_Time_In_Minutes__c = 432;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.Id;
        testWo1.Work_Order_Total_Linear_Ft__c = 1;
        testWo1.Machine__c = machine.Name;
        testWo1.Product_Name__c = or1.ProductID__c;
        testWo1.Is_this_a_Trim_Work_Order__c = true;
        insert testWo1;

        Scheduling__c scheduling1 = new Scheduling__c(
            Operator__c = operator.Id,
            WorkOrder__c = testWo1.Id,
            Machine__c = machine.Id,
            StartTime__c = Datetime.now(),
            EndTime__c = Datetime.now().addDays(5)
        );
        insert scheduling1;

        Test.startTest();
        WorkOrdersWeekSchedule.checkWOScheduling(testWo1);
        Test.stopTest();
    }

    @isTest
    public static void getWOQueryLocatorTest(){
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
        machine.Minimum_No_Operators__c = 2;
        machine.Maximum_No_Operators__c = 5;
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

        Test.startTest();
        WorkOrdersWeekSchedule.getWOQueryLocator(true, testWo1.Machine__c);
        WorkOrdersWeekSchedule.getWOQueryLocator(false, testWo1.Machine__c);
        Test.stopTest();

    }

    @isTest
    public static void getFieldValueTest() {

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
        machine.Minimum_No_Operators__c = 2;
        machine.Maximum_No_Operators__c = 5;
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

        Test.startTest();
        WorkOrdersWeekSchedule.getFieldValue(testWo1, testWo1.Machine__c);
        Test.stopTest();
    }

    // @IsTest
    // private static void shouldCheckWOSchedulingStatus() {
    //     Machines_Order__c mc = new Machines_Order__c(
    //         Order__c = 'testMachine,Schlebach',
    //         Original_Order__c = 'testMachine,Schlebach'
    //     );
    //     insert mc;
       
    //     Operator__c operator1 = new Operator__c(
    //         Is_Active__c = true,
    //         Name = 'operator1',
    //         UserName__c = 'testoperator1',
    //         Password__c = '123',
    //         Work_Time__c = 'Normal - Day',
    //         Lunch_break__c = '15 min - twice/day',
    //         Day_of_week__c = 'M-F'
    //     );
    //     insert operator1;

    //     Machine__c machine1 = new Machine__c(
    //         Color__c = '#FFFFFF',
    //         DaysToBeDone__c = 4,
    //         Is_Active__c = true,
    //         Location__c = 'Building A',
    //         Maximum_No_Operators__c = 2,
    //         Minimum_No_Operators__c = 1,
    //         Name = 'Schlebach',
    //         Time_to_Repair__c = 2
    //     );

    //     insert machine1;

    //     Machine__c machine2 = new Machine__c(
    //         Color__c = '#FFFFFF',
    //         DaysToBeDone__c = 4,
    //         Is_Active__c = true,
    //         Location__c = 'Building A',
    //         Maximum_No_Operators__c = 2,
    //         Minimum_No_Operators__c = 1,
    //         Name = 'Schlebach',
    //         Time_to_Repair__c = 2
    //     );

    //     insert machine2;

    //     Machine__c machine3 = new Machine__c(
    //         Color__c = '#FFFFFF',
    //         DaysToBeDone__c = 4,
    //         Is_Active__c = true,
    //         Location__c = 'Building A',
    //         Maximum_No_Operators__c = 2,
    //         Minimum_No_Operators__c = 1,
    //         Name = 'Schlebach',
    //         Time_to_Repair__c = 2
    //     );

    //     insert machine3;


    //     Unavailability__c unv1 = new Unavailability__c(
    //         StartTime__c = Datetime.now(),
    //         EndTime__c = Datetime.now().addMinutes(15),
    //         Reason__c = 'Sick',
    //         Operator__c = operator1.Id,
    //         Machine__c = machine1.Id,
    //         RecordTypeId = Schema.SObjectType.Unavailability__c.getRecordTypeInfosByName().get('Operator').getRecordTypeId()
    //     );
    //     insert unv1;

    //     Material__c material1 = new Material__c(
    //         RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Coil').getRecordTypeId(),
    //         Name = 'testMaterial',
    //         Product_is_Active__c = true,
    //         Coil_Gauge__c = '10 GA',
    //         Coil_Width__c = '10.000',
    //         Coil_Paint_System__c = 'Polyester',
    //         Coil_Color__c = 'Economy Light Beige',
    //         Coil_Grade__c = '30 GR',
    //         Coil_Substrate__c = 'Aluminium',
    //         Coil_Speciality_Finish__c = 'Embossed'
    //     );
    //     insert material1;

    //     Coil_Inventory__c coIn = new Coil_Inventory__c(
    //         Date_Received__c = Date.today(),
    //         Material_Name__c = material1.Id,
    //         Coil_Weight__c = 200,
    //         Metroll_Coil_Weight__c = 100,
    //         Estimated_Linear_Ft__c = 90
    //     );
    //     insert coIn;

    //     Product2 product1 = new Product2(
    //         Name = 'testProduct',
    //         IsActive = true,
    //         Family = 'PANEL',
    //         Sub_Family_1__c = 'PBR',
    //         Material_Record_Type__c = 'MANUFACTURED',
    //         ACT_Buildings__c = true,
    //         ACT_Numbers__c = 56300,
    //         Weight_per_UM__c = 2.6890,
    //         Description = 'test', 
    //         Products__c = 'PBR',
    //         Gauge__c = '26 GA',
    //         Color__c = 'Bare - Galvalume',
    //         QuantityUnitOfMeasure = 'LF',
    //         Allowed_to_Purchase_on_the_Portal__c = true,
    //         Paint_System__c = 'N/A',
    //         Raw_Material_Assigned__c = material1.Id
    //     );
    //     insert product1;

    //     Material__c material2 = new Material__c(
    //         RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId(),
    //         Name = 'material2',
    //         Product_Catalog_Name__c = product1.Id
    //     );
    //     insert material2;

    //     Contact contact = new Contact(
    //         LastName = 'test',
    //         Email = 'tws1@re.qw',
    //         Phone = '12513512'
    //     );
    //     insert contact;

    //     Account accCustomer = new Account(
    //         RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId(),
    //         Name = 'test',
    //         Account_Manager__c = 'Carlos-New',
    //         Phone = '124124124',
    //         Email__c = 'test@test.test',
    //         Default_Bill_to_Contact__c = contact.Id
    //     );
    //     insert accCustomer;

    //     Order order1 = new Order(
    //         AccountId = accCustomer.Id,
    //         Status = 'In Creation',
    //         EffectiveDate = Date.today(),
    //         Order_Due_Date__c = Date.today().addDays(10),
    //         ShipToContactId = contact.Id,
    //         valCustomerPickupWillCall__c = true

    //     );
    //     insert order1;

       
        
    //     WorkOrder__c wo1 = new WorkOrder__c(
    //         RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId(),
    //         Customer_Account__c = accCustomer.Id,
    //         Order_No_SF__c = order1.Id,
    //         Product_to_Manufacture__c = material2.Id
            
    //     );
    //     insert wo1;

    //     WorkOrder__c wo2 = new WorkOrder__c(
    //         RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId(),
    //         Customer_Account__c = accCustomer.Id,
    //         Order_No_SF__c = order1.Id,
    //         Product_to_Manufacture__c = material2.Id,
    //         Status__c = 'New',
    //         Work_Order_Due_Date__c = Date.today().addDays(2),
    //         Machine__c = 'Schlebach'

            
    //     );
    //     insert wo2;

    //     Coil_Usage__c coUs = new Coil_Usage__c(
    //         Work_Order_No__c = wo1.Id,
    //         Coil_Id__c = coIn.Id,
    //         Date_of_Use__c = Date.today(),
    //         Employee_Name__c = 'Arballo, John',
    //         Linear_Feet_Used__c = 1,
    //         Linear_Feet_Scrapped__c = 1,
    //         Scrap_Type__c = 'Normal',
    //         Scrap_Usability__c = 'Usable'
    //     );
    //     insert coUs;

    //     Coil_Usage__c coUs1 = new Coil_Usage__c(
    //         Work_Order_No__c = wo2.Id,
    //         Coil_Id__c = coIn.Id,
    //         Date_of_Use__c = Date.today(),
    //         Employee_Name__c = 'Arballo, John',
    //         Linear_Feet_Used__c = 1,
    //         Linear_Feet_Scrapped__c = 1,
    //         Scrap_Type__c = 'Normal',
    //         Scrap_Usability__c = 'Usable'
    //     );
    //     insert coUs1;

    //     Scheduling__c scheduling1 = new Scheduling__c(
    //         Operator__c = operator1.Id,
    //         WorkOrder__c = wo1.Id,
    //         Machine__c = machine1.Id,
    //         StartTime__c = Datetime.now().addMinutes(30),
    //         EndTime__c = Datetime.now().addDays(5)
    //     );
    //     insert scheduling1;


    //     Test.startTest();
    //     List<WorkOrder__c> woList = [
    //         SELECT Id, (SELECT Id,  StartTime__c, EndTime__c FROM Scheduling__r) FROM WorkOrder__c LIMIT 1
    //     ];
    //     if (!woList.isEmpty()) {
    //         String result = WorkOrdersWeekSchedule.checkWOScheduling(woList.get(0));
    //     }
    //     Test.stopTest();

        
    // }

    @IsTest
    private static void testGetMachineValueName() {
        Machines_Order__c mc = new Machines_Order__c(
            Order__c = 'PBR Roll Former,7.2 Roll Former,EconoRib Roll Former,CoroDek,Schlebach,Bradbury Panther Club Slitter,Purlin Mill,B-Deck Roll Former,26 Bradbury Folder,13 Bradbury Folder',
            Original_Order__c = '7.2 Roll Former,EconoRib Roll Former,CoroDek,Schlebach,Bradbury Panther Club Slitter,Purlin Mill,B-Deck Roll Former,26 Bradbury Folder,13 Bradbury Folder,PBR Roll Former'
        );
        insert mc;
       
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

        Machine__c machine1 = new Machine__c(
            Color__c = '#FFFFFF',
            DaysToBeDone__c = 4,
            Is_Active__c = true,
            Location__c = 'Building A',
            Maximum_No_Operators__c = 2,
            Minimum_No_Operators__c = 1,
            Name = 'testMachine',
            Time_to_Repair__c = 2
        );

        Machine__c machine2 = new Machine__c(
            Color__c = '#FFFFFF',
            DaysToBeDone__c = 4,
            Is_Active__c = true,
            Location__c = 'Building A',
            Maximum_No_Operators__c = 2,
            Minimum_No_Operators__c = 1,
            Name = 'Schlebach',
            Time_to_Repair__c = 2
        );

        Machine__c machine3 = new Machine__c(
            Color__c = '#FFFFFF',
            DaysToBeDone__c = 4,
            Is_Active__c = true,
            Location__c = 'Building A',
            Maximum_No_Operators__c = 2,
            Minimum_No_Operators__c = 1,
            Name = 'PBR Roll Former',
            Time_to_Repair__c = 2
        );

        insert new List<Machine__c> { machine1, machine2, machine3 };


        Unavailability__c unv1 = new Unavailability__c(
            StartTime__c = Datetime.now(),
            EndTime__c = Datetime.now().addMinutes(15),
            Reason__c = 'Sick',
            Operator__c = operator1.Id,
            Machine__c = machine1.Id,
            RecordTypeId = Schema.SObjectType.Unavailability__c.getRecordTypeInfosByName().get('Operator').getRecordTypeId()
        );
        insert unv1;

        Material__c material1 = new Material__c(
            RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Coil').getRecordTypeId(),
            Name = 'testMaterial',
            Product_is_Active__c = true,
            Coil_Gauge__c = '10 GA',
            Coil_Width__c = '10.000',
            Coil_Paint_System__c = 'Polyester',
            Coil_Color__c = 'Economy Light Beige',
            Coil_Grade__c = '30 GR',
            Coil_Substrate__c = 'Aluminium',
            Coil_Speciality_Finish__c = 'Embossed'
        );
        insert material1;

        Coil_Inventory__c coIn = new Coil_Inventory__c(
            Date_Received__c = Date.today(),
            Material_Name__c = material1.Id,
            Coil_Weight__c = 200,
            Metroll_Coil_Weight__c = 100,
            Estimated_Linear_Ft__c = 90
        );
        insert coIn;

        Product2 product1 = new Product2(
            Name = 'testProduct',
            IsActive = true,
            Family = 'PANEL',
            Sub_Family_1__c = 'PBR',
            Material_Record_Type__c = 'MANUFACTURED',
            ACT_Buildings__c = true,
            ACT_Numbers__c = 56300,
            Weight_per_UM__c = 2.6890,
            Description = 'test', 
            Products__c = 'PBR',
            Gauge__c = '26 GA',
            Color__c = 'Bare - Galvalume',
            QuantityUnitOfMeasure = 'LF',
            Allowed_to_Purchase_on_the_Portal__c = true,
            Paint_System__c = 'N/A',
            Raw_Material_Assigned__c = material1.Id
        );
        insert product1;

        Material__c material2 = new Material__c(
            RecordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId(),
            Name = 'material2',
            Product_Catalog_Name__c = product1.Id
        );
        insert material2;

        Contact contact = new Contact(
            LastName = 'test',
            Email = 'tws1@re.qw',
            Phone = '12513512'
        );
        insert contact;

        Account accCustomer = new Account(
            RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId(),
            Name = 'test',
            Account_Manager__c = 'Internet Sales - Paid',
            Phone = '124124124',
            Email__c = 'test@test.test',
            Default_Bill_to_Contact__c = contact.Id
        );
        insert accCustomer;

        Order order1 = new Order(
            AccountId = accCustomer.Id,
            Status = 'In Creation',
            EffectiveDate = Date.today(),
            Order_Due_Date__c = Date.today().addDays(10),
            ShipToContactId = contact.Id,
            valCustomerPickupWillCall__c = true

        );
        insert order1;

       
        
        WorkOrder__c wo1 = new WorkOrder__c(
            RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId(),
            Customer_Account__c = accCustomer.Id,
            Order_No_SF__c = order1.Id,
            Product_to_Manufacture__c = material2.Id
            
        );

        WorkOrder__c wo2 = new WorkOrder__c(
            RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId(),
            Customer_Account__c = accCustomer.Id,
            Order_No_SF__c = order1.Id,
            Product_to_Manufacture__c = material2.Id,
            Status__c = 'New',
            Work_Order_Due_Date__c = Date.today().addDays(2),
            Machine__c = machine3.Name

            
        );
        insert new List<WorkOrder__c> { wo1, wo2 };

        Coil_Usage__c coUs = new Coil_Usage__c(
            Work_Order_No__c = wo1.Id,
            Coil_Id__c = coIn.Id,
            Date_of_Use__c = Date.today(),
            Employee_Name__c = 'Patel, Anand',
            Linear_Feet_Used__c = 1,
            Linear_Feet_Scrapped__c = 1,
            Scrap_Type__c = 'Normal',
            Scrap_Usability__c = 'Usable'
        );

        Coil_Usage__c coUs1 = new Coil_Usage__c(
            Work_Order_No__c = wo2.Id,
            Coil_Id__c = coIn.Id,
            Date_of_Use__c = Date.today(),
            Employee_Name__c = 'Patel, Anand',
            Linear_Feet_Used__c = 1,
            Linear_Feet_Scrapped__c = 1,
            Scrap_Type__c = 'Normal',
            Scrap_Usability__c = 'Usable'
        );
        insert new List<Coil_Usage__c> { coUs, coUs1 };

        Scheduling__c scheduling1 = new Scheduling__c(
            Operator__c = operator1.Id,
            WorkOrder__c = wo2.Id,
            Machine__c = machine3.Id,
            StartTime__c = Datetime.now().addMinutes(30),
            EndTime__c = Datetime.now().addDays(5)
        );
        Test.startTest();
        insert scheduling1;


        
        List<WorkOrder__c> woList = [
            SELECT Id, Machine__c, Pre_Step_Machine__c, Pre_Machine_Schedule_End__c,
            (SELECT Id,  StartTime__c, EndTime__c FROM Scheduling__r), (SELECT Id, Total_Length_in_Inches__c FROM Order_Line_Items__r)
            FROM WorkOrder__c
            WHERE Id = :wo2.Id 
            LIMIT 1
        ];
        if (!woList.isEmpty()) {
            String result = WorkOrdersWeekSchedule.getMachineValueName(woList.get(0), woList.get(0).Machine__c);
        }
        Test.stopTest();
    }
}