/**
 * Developer: Colby Flye - colby@omnivodigital.com
 * Purpose: This class is the controller for the functionality of the Loading Event Review Page that allows managers to review Order Line Items.
 */
public class LoadingEventReviewController {
    public Integer currentOrderIndex {get; set;}
    public Order currentOrder {get; set;}
    public List<Order> orders {get; set;}
    public List<Order_Line_Item__c> orderLineItems {get; set;}
    public Boolean hasMoreOrders {get; set;}
    public Id recordId {get;set;}
    public Schedule_Loading_Event__c eve {get;set;}
    
    //This is the contructor which Initializes the event, and the orders. We do the initial Load of the Order Line Items
    public LoadingEventReviewController() {
        recordId = apexpages.currentpage().getparameters().get('id');
        currentOrderIndex = 0;
        eve = [SELECT Id, Signature_Name__c, Loader_Began_Loading__c, Loader_Finished_Loading__c, Name, Reviewed_Date__c, Notes_as_to_why_bypassed__c FROM Schedule_Loading_Event__c WHERE Id =: recordId LIMIT 1];
        List<Order_to_Loading_Event__c> OTEList = [SELECT Id, Order__c FROM Order_to_Loading_Event__c WHERE Schedule_Loading_Event__c =: recordId];
        System.debug(OTEList);
        Set<Id> orderIds = new Set<Id>();
        for(Order_to_Loading_Event__c OTE : OTEList){
            orderIds.add(OTE.Order__c);
        }
        orders = [SELECT Id, Name, OrderNumber FROM Order WHERE Id IN: orderIds];
        loadOrderLineItems();
    }
    //Upon load we will stamp the date for the Event, this will trigger code to enable the 'Load' button to proceed.
    public void stampDate(){
        eve.Reviewed_Date__c = System.today();
        update eve;
    }
    //This method will load Order Line Items based on the index of the current order. When the last order is return we return and display the success message.
    public void loadOrderLineItems() {
        if (currentOrderIndex >= orders.size()) {
            hasMoreOrders = false;
            return;
        }
        
        hasMoreOrders = true;
        currentOrder = orders[currentOrderIndex];
        orderLineItems = new List<Order_Line_Item__c>();
        List<Order_Line_Item__c> tempOrderLineItems = [SELECT Id, Name, ByPass_Loading_Event__c, Sort_Order__c, Order_Line_Description__c, QTY_Ordered__c, Order_Line_WO_Status__c, Total_Estimated_Weight__c, Quantity_Remaining__c, ProductID__r.Family 
                          FROM Order_Line_Item__c
                          WHERE Order__c = :currentOrder.Id
                          AND(
                            Quantity_Remaining__c > 0 OR 
                            Order_Line_WO_Status__c != 'Picked Up or Delivered' OR 
                            ProductID__r.Family != 'SERVICES'
                          )
                          ORDER BY Sort_Order__c];
        for(Order_Line_Item__c oli : tempOrderLineItems){
            if(oli.Order_Line_WO_Status__c == 'Picked Up or Delivered'){
                continue;
            }
            else if(oli.Quantity_Remaining__c == 0){
                continue;
            }
            else if(oli.ProductID__r.Family == 'SERVICES'){
                continue;
            }else{
                orderLineItems.add(oli);
            }
        }
    }
    
    //Navigates to the next order
    public void nextOrder() {
        update orderLineItems;
        currentOrderIndex++;
        saveNotes();
        loadOrderLineItems();
    }
    //Saves the Notes
    public void saveNotes() {
        update eve;
    }
    //Selects all Order Line Items
    public void selectAll() {
        for (Order_Line_Item__c oli : orderLineItems) {
            oli.ByPass_Loading_Event__c = true;
        }


    }
    //deselects all Order Line Items
    public void deselectAll() {
        for (Order_Line_Item__c oli : orderLineItems) {
            oli.ByPass_Loading_Event__c = false;
        }
    }
    
}