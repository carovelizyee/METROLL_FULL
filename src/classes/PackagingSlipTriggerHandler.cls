/**
 * @CreatedDate:16/05/2022 
 * @Purpose:Handler class for PackagingSlipTrigger
**/

public class PackagingSlipTriggerHandler {
 /**
 * @MethodName:AfterInsertUpdateOrderStatus
 * @Purpose:After Insert Get all Order and Order line items related to PackagingSlip and update Order status
 * @Parameter:List<Packing_Slip__c> newPackagingSlip
 * @Return:none
 **/   
 public static void AfterInsertUpdateOrderStatus(List<Packing_Slip__c> newPackagingSlipList){
    Set<String> endStateStatus = new Set<String>{'Picked Up Or Delivered','Not Applicable','CANCELLED','RETURNED'};
    Set<Id> OrderIds=new  Set<Id>();
    List<Order> orderListToUpdate=new List<Order>();  
     
     if(newPackagingSlipList!=null){
         for(Packing_Slip__c packagingSlip:newPackagingSlipList){
             OrderIds.add(packagingSlip.Order__c);
         }
         System.debug('OrderIds'+OrderIds);
         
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
 
/**
 * @MethodName:AfterUpdateUpdateOrderStatus
 * @Purpose:After update Get all Order and Order line items related to PackagingSlip and update Order status
 * @Parameter:List<Packing_Slip__c> newPackagingSlip,Map<Id, Packing_Slip__c> oldPackagingSlipMap
 * @Return:none
 **/   
 public static void AfterUpdateUpdateOrderStatus(List<Packing_Slip__c> newPackagingSlipList,Map<Id, Packing_Slip__c> oldPackagingSlipMap){
    Set<String> endStateStatus = new Set<String>{'Picked Up Or Delivered','Not Applicable','CANCELLED','RETURNED'};
    Set<Id> OrderIds=new  Set<Id>();
    List<Order> orderListToUpdate=new List<Order>();  
     
     if(newPackagingSlipList!=null){
         for(Packing_Slip__c packagingSlip:newPackagingSlipList){
             OrderIds.add(packagingSlip.Order__c);
         }
         System.debug('OrderIds'+OrderIds);
         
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
   
}