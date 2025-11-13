public class OrderLineItemButton {
    @InvocableMethod(category='Order')
    public static void sendOrderLineItem(List<Id> orderId){
        
        Set<Id> orderIds = new Set<Id>();
        for(ID ids : orderId){
            orderIds.add(ids);
        }
        OrderLineItemHandler.SortLineItems(orderIds);
        
    }
    
}