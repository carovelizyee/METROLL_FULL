public class MaintenanceModalController {
    
    @AuraEnabled
    public static String updateWorkOrderToComplete(Id workOrderId){
        String result = null;
        
        WorkOrder__c workOrder = new WorkOrder__c(Id = workOrderId, Status__c = 'Completed');
        
        try{
            update workOrder;
            result = 'Success';
        } catch (Exception e){
            result = e.getMessage();
        }

        return result;
    }
}