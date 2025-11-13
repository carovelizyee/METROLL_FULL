global class InventoryDataBatch implements Database.Batchable<inventory_data__c> {
    global Iterable<inventory_data__c> start(Database.BatchableContext bc) {
        list <inventory_data__c> invData = [select 
        id, 
        name, 
        item__c, 
        simplified_name__c,
        Reorder_Amount__c, 
        minimum_at_metroll_floor__c,  
        material_record_type__c, 
        coil_color__c, 
        coil_width__c, 
        coil_substrate__c, 
        text_filter__c, 
        coil_gauge__c,
        average_monthly__c,
        reorder__c 
        from inventory_data__c]; 
        return invdata;
    }
    global void execute(Database.BatchableContext bc, List<inventory_data__c> records){
        inventoryHelper.getData2(records);
    }    
    global void finish(Database.BatchableContext bc){
        // execute any post-processing operations
    }    
}