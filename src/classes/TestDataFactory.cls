@isTest
public with sharing class TestDataFactory {
    public static void initTestData() {

        Machines_Order__c mc = new Machines_Order__c(
            Order__c = 'testMachine,Schlebach',
            Original_Order__c = 'testMachine,Schlebach'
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

        insert machine2;

        Unavailability__c unv1 = new Unavailability__c(
            StartTime__c = Datetime.now(),
            EndTime__c = Datetime.now().addMinutes(15),
            Reason__c = 'Sick',
            Operator__c = operator1.Id,
            Machine__c = machine2.Id,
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
            Gauge__c = '14 GA',
            // Color__c = 'Bare',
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
            Account_Manager__c = 'In-House-Open',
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

       

        WorkOrder__c wo2 = new WorkOrder__c(
            RecordTypeId = Schema.SObjectType.WorkOrder__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId(),
            Customer_Account__c = accCustomer.Id,
            Order_No_SF__c = order1.Id,
            Product_to_Manufacture__c = material2.Id,
            Status__c = 'New',
            Work_Order_Due_Date__c = Date.today().addDays(4),
            To_Be_Scheduled__c = true,
            Urgent__c = false,
            Machine__c = 'Schlebach'
        );
        insert wo2;

        Bundle__c bundle = new Bundle__c();
        bundle.WorkOrder__c = wo2.Id;
        insert bundle;

        Coil_Usage__c coUs = new Coil_Usage__c(
            Work_Order_No__c = wo2.Id,
            Coil_Id__c = coIn.Id,
            Date_of_Use__c = Date.today(),
            Employee_Name__c = 'Marchan, Diorem',
            Linear_Feet_Used__c = 1,
            Linear_Feet_Scrapped__c = 1,
            Scrap_Type__c = 'Normal',
            Scrap_Usability__c = 'Usable'
        );
        insert coUs;

        Coil_Usage__c coUs1 = new Coil_Usage__c(
            Work_Order_No__c = wo2.Id,
            Coil_Id__c = coIn.Id,
            Date_of_Use__c = Date.today(),
            Employee_Name__c = 'Marchan, Diorem',
            Linear_Feet_Used__c = 1,
            Linear_Feet_Scrapped__c = 1,
            Scrap_Type__c = 'Normal',
            Scrap_Usability__c = 'Usable'
        );
        insert coUs1;

        Scheduling__c scheduling1 = new Scheduling__c(
            Operator__c = operator1.Id,
            WorkOrder__c = wo2.Id,
            Machine__c = machine2.Id,
            StartTime__c = Datetime.now(),
            EndTime__c = Datetime.now().addDays(5)
        );
        insert scheduling1;

    }
}