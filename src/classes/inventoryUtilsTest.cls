@isTest
public with sharing class inventoryUtilsTest {
    @isTest 
    static void testMethod1(){
        string recordTypeId = [select id from recordtype where developerName ='Coil' and sobjecttype='Material__c'].id;
        material__c newMaterial = new material__c(
            Coil_Gauge__c = '24 GA',
            Coil_width__c = '36.625',
            Coil_Paint_System__c = 'SMP',
            Coil_color__c = 'Polar White',
            Coil_grade__c = '80 GR',
            coil_substrate__c = 'Galvalume',
            Coil_Speciality_Finish__c  ='Specialty Paint',
            product_is_active__c = true,
            name = 'Polar White coil',
            recordtypeid = recordtypeid
        );
        insert newMaterial;
        Contact cnt = new Contact();
        cnt.LastName = 'Test873682';
        cnt.Email = 'test873682@test.com';
        insert cnt;
        Account acc = new Account();
        acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Vendor').getRecordTypeId();
        acc.Name = 'Test928633';
        acc.Email__c = 'test873682@test.com';
        acc.Default_Bill_to_Contact__c=cnt.Id;
        insert acc;
        Purchase_order__c po = new purchase_order__c();
        //po.due_date__c = date.today()+120;
        po.name='Test Order';
        po.vendor_account_name__c =  acc.id;
        insert po;
        PO_Line_item__c poli = new po_line_item__c();
        
        poli.material_name__c =newMaterial.id;
        poli.Metroll_po_number__c = po.id;
        insert poli;
        
        Inventory_data__c invData = new inventory_data__c(
            reorder_amount__c =50000,
            minimum_at_metroll_floor__c =100,
            material_record_type__C = 'Coil',
            coil_color__c = 'Polar White',
            Coil_width__c = '36.625',
            coil_substrate__c = 'Galvalume',
            coil_gauge__c = '26 GA',
            average_monthly__c = 150

        );



        insert invdata;
        InventoryInternalData__c invD = new inventoryInternalData__c();
        invD.act__c=100;
        invD.amountToRelease__c=100;
        invD.amountToReorder__c=100;
        invD.availableAfter60__c=100;
        invD.availableDistant__c=100;
        invD.availablein30days__c=100;
        invD.availablein60days__c=100;
        invD.averagemonthstock__c=100;
        invD.color__c='100';
        invD.currentlyAvailableToMetroll__c=100;
        invD.delayed__c=100;
        invD.fullname__c='100';
        invD.name='100';
        invD.pendingProduction__c=100;
        invD.readyToShipLocal__c=100;
        invD.release__c='100';
        invD.reorder__c='100';
        invD.reorderAmount__c=100;
        invD.total__c=100;
        invD.totalsWoWorkingOrders__c=100;
        insert invd;
        inventoryHelper.getDataRecords();
       InventoryHelper.internalDataExecuteBatch();
        InventoryHelper.getData();
      

    }
}