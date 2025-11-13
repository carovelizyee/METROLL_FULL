/**
 * @CreatedDate:17/05/2022 
 * @Purpose:Batch class to update Order status
**/
global class BatchToUpdateOrderStatus implements Database.Batchable<sObject>{

global Database.QueryLocator start(Database.BatchableContext BC) {
     String currentDateTime='2022-05-17T00:00:00Z';
     //Collect the batches of records of Order to be passed to execute
     String query = 'SELECT Id, Status, OrderNumber, CreatedDate  '
                     + 'FROM Order ';
    
                //     + 'WHERE CreatedDate >=2022-05-17T00:00:00Z ';
    
                   //  + ' AND Id=\'8018F000000Hc6gQAC\' ';
     
     System.debug('query'+query);
     
     return Database.getQueryLocator(query);
 }
 
  global void execute(Database.BatchableContext BC, List<Order> orderScopeList) {
      Set<String> endStateStatus = new Set<String>{'Picked Up Or Delivered','Not Applicable','CANCELLED','RETURNED'};
      Set<Id> OrderIds=new  Set<Id>();
      List<Order> orderListToUpdate=new List<Order>(); 
      
       if(orderScopeList!=null){
           //Process on each order  
           for(Order order:orderScopeList){
               OrderIds.add(order.Id);
           }
           //Get Order Line Items
           List<Order> orderList = [SELECT Id, Name, (SELECT Id, Order_Line_WO_Status__c FROM Order_Line_Items__r) FROM Order WHERE Id IN:OrderIds];
           
           //System.debug('orderList'+orderList);
           System.debug('orderList'+orderList);
          
           for(Order order:orderList){
             System.debug('Order_Line_Items__r'+order.Order_Line_Items__r);
             System.debug('Order_Line_Items__r'+order.Order_Line_Items__r.size());
              
              if(order.Order_Line_Items__r!=null && order.Order_Line_Items__r.size()>0){     
                  boolean isAllEndstate = true;
               for(Order_Line_Item__c orderItem:order.Order_Line_Items__r){
                   
                   if(!endStateStatus.contains(orderItem.Order_Line_WO_Status__c)){
                        isAllEndstate = false;
                        break;
                   }
                }
               
               System.debug('isAllEndstate'+isAllEndstate);
             
               if(isAllEndstate){
                  order.Status = 'Picked Up / Delivered';
                  orderListToUpdate.add(order);
                 }   
              }
           }
           
           if(orderListToUpdate!=null){
              System.debug('orderListToUpdate'+orderListToUpdate);
              //Update Order
              update orderListToUpdate;
           }
          
           
       }
         
  }     
      
    
 global void finish(Database.BatchableContext BC) { 
     AsyncApexJob job = [SELECT Id, Status, NumberOfErrors,
                         JobItemsProcessed,
                         TotalJobItems, CreatedBy.Email
                         FROM AsyncApexJob
                         WHERE Id = :bc.getJobId()];
     System.debug(job.Id + ' records processed!');
 }
    
    
}