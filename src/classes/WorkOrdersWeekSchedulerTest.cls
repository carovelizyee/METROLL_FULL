@IsTest
public with sharing class WorkOrdersWeekSchedulerTest {
    public static String CRON_EXP = '0 0 0 3 9 ? 2042';
    
    @TestSetup
    static void makeData(){            
        Machines_Order__c mc = new Machines_Order__c(
            Order__c = 'testMachine,Schlebach',
            Original_Order__c = 'testMachine,Schlebach'
        );
        insert mc;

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
        machine.Name = 'testMachine';
        machine.Minimum_No_Operators__c = 2;
        machine.Maximum_No_Operators__c = 5;
        machine.Color__c = '#FFFFFF';
        machine.DaysToBeDone__c = 5;
        machine.Time_to_Repair__c = 3;
        machine.Location__c = 'Building A';
        insert machine;

        Machine__c machine1 = new Machine__c();
        machine1.Name = 'Schlebach';
        machine1.Minimum_No_Operators__c = 2;
        machine1.Maximum_No_Operators__c = 5;
        machine1.Color__c = '#FFFFFF';
        machine1.DaysToBeDone__c = 5;
        machine1.Time_to_Repair__c = 3;
        machine1.Location__c = 'Building A';
        insert machine1;
		
        List<WorkOrder__c> toInsert = new List<WorkOrder__c>();
        WorkOrder__c testWo1 = new WorkOrder__c();
        testWo1.sk_Qty_to_Make__c = 10;
        testWo1.Needed_Coil_Name__c = material.Id;
        testWo1.Production_Time_In_Minutes__c = 432;
        testWo1.Product_to_Manufacture__c = material2.Id;
        testWo1.Order_No_SF__c = order.Id;
        testWo1.Work_Order_Total_Linear_Ft__c = 1;
        testWo1.Machine__c = 'Schlebach';
        testWo1.Product_Name__c = or1.ProductID__c;
        testWo1.Is_this_a_Trim_Work_Order__c = true;
        testWo1.Work_Order_Due_Date__c = Date.today().addDays(-4);
        testWo1.Urgent__c = true;
        toInsert.add(testWo1);
        WorkOrder__c testWo2 = new WorkOrder__c();
        testWo2.sk_Qty_to_Make__c = 10;
        testWo2.Needed_Coil_Name__c = material.Id;
        testWo2.Production_Time_In_Minutes__c = 432;
        testWo2.Product_to_Manufacture__c = material2.Id;
        testWo2.Order_No_SF__c = order.Id;
        testWo2.Work_Order_Total_Linear_Ft__c = 1;
        testWo2.Machine__c = 'Schlebach';
        testWo2.Product_Name__c = or1.ProductID__c;
        testWo2.Is_this_a_Trim_Work_Order__c = true;
        testWo2.Work_Order_Due_Date__c = Date.today().addDays(4);
        toInsert.add(testWo2);
        WorkOrder__c testWo3 = new WorkOrder__c();
        testWo3.sk_Qty_to_Make__c = 10;
        testWo3.Needed_Coil_Name__c = material.Id;
        testWo3.Production_Time_In_Minutes__c = 432;
        testWo3.Product_to_Manufacture__c = material2.Id;
        testWo3.Order_No_SF__c = order.Id;
        testWo3.Work_Order_Total_Linear_Ft__c = 1;
        testWo3.Machine__c = 'Schlebach';
        testWo3.Product_Name__c = or1.ProductID__c;
        testWo3.Is_this_a_Trim_Work_Order__c = true;
        testWo3.Work_Order_Due_Date__c = Date.today().addDays(6);
        toInsert.add(testWo3);
        insert toInsert;

        Scheduling__c scheduling1 = new Scheduling__c(
            Operator__c = operator.Id,
            WorkOrder__c = testWo1.Id,
            Machine__c = machine.Id,
            StartTime__c = Datetime.now(),
            EndTime__c = Datetime.now().addDays(5)
        );
        insert scheduling1;    
    }

    @IsTest
    static void shouldScheduleJob() {
        Test.startTest();
        // Schedule the test job
    
        String jobId = System.schedule('testBasicScheduledApex',
            CRON_EXP, 
            new WorkOrdersWeekScheduler());
    
        // Get the information from the CronTrigger API object
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, 
            NextFireTime
            FROM CronTrigger WHERE id = :jobId];
    
        // Verify the expressions are the same
        System.assertEquals(CRON_EXP, 
            ct.CronExpression);
    
        // Verify the job has not run
        System.assertEquals(0, ct.TimesTriggered);
        Test.stopTest();
        
    }

    @IsTest
    static void sendErrorEmail() {
        WorkOrdersWeekScheduler.senderrorEmail('Error in WorkOrdersWeekScheduler: test',true);
    }
}