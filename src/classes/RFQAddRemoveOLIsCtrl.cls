public class RFQAddRemoveOLIsCtrl {
    Id recordId;
    public Integer step {get;set;}
    public List<Order_Line_Item__c> delOLI {get;set;}
    public List<Order_Line_Item__c> addOLI {get;set;}
    public Shipment__c shipRecord {get;set;}
    public Integer offsetAdd {get;set;}
    public Set<Id> ordIds {get;set;}
    public boolean hasAddOLIs {
        get {
            return addOLI != null && addOLI.size() > 0;
        }
    }
    public boolean hasDelOLIs {
        get {
            return delOLI != null && delOLI.size() > 0;
        }
    }
    Public RFQAddRemoveOLIsCtrl(ApexPages.StandardController controller){
        recordId = controller.getId();
        step = 0;
        offsetAdd = 0;
        delOLI = [SELECT id, Selected__c, Order__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, 
                  Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c FROM Order_Line_Item__c WHERE Shipment__c = : recordId LIMIT 100];
        shipRecord = [SELECT id,name,Purchase_Order__c, (SELECT id, Order__c FROM Shipment_Delivery_Groups__r) FROM Shipment__c WHERE ID = :recordId];
        ordIds = new Set<Id>();
        for(Shipment_Delivery_Group__c shipGroup : shipRecord.Shipment_Delivery_Groups__r){
            if(shipGroup.Order__c != null)
                ordIds.add(shipGroup.Order__c);
        }
        addOLI = [SELECT id, Selected__c, Order__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, 
                  Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c FROM Order_Line_Item__c WHERE Order__c IN : ordIds AND Shipment__c = null LIMIT 100];
        for(Order_Line_Item__c oli : delOLI){ oli.selected__c = false;
        } 
        for(Order_Line_Item__c oli : addOLI){
            oli.selected__c = false;
        } 
    }
    public void removeOLIs(){
        step = 1;
        List<Order_Line_Item__c> olisToRemove = new List<Order_Line_Item__c>();
        for(Order_Line_Item__c oli : delOLI){
            if(oli.selected__c){
                oli.Shipment__c = null;
                oli.Shipment_Delivery_Group__c = null;
                olisToRemove.add(oli);
            }
        }
        if(olisToRemove.size()>0) update olisToRemove;
        offsetAdd = 0;
        
    }
    public void skipRemoval(){
        step = 1;       
    }
    public void DEselectAllDel(){
        step = 0;    
        for(Order_Line_Item__c oli : delOLI){  oli.selected__c = false;
        }
    }
    public void DEselectAll(){
        step = 1;    
        for(Order_Line_Item__c oli : addOLI){ oli.selected__c = false;
        }
    }
    public void selectAllDel(){
        step = 0;    
        for(Order_Line_Item__c oli : delOLI){  oli.selected__c = true;
        }
    }
    public void selectAll(){
        step = 1;    
        for(Order_Line_Item__c oli : addOLI){ oli.selected__c = true;
        }
    }
    public void nextHundredDel(){
        offsetAdd = offsetAdd + 100;
        delOLI = [SELECT id, Selected__c, Order__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, 
                  Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c FROM Order_Line_Item__c WHERE Shipment__c = : recordId LIMIT 100 OFFSET :offsetAdd];
        for(Order_Line_Item__c oli : delOLI){  oli.selected__c = false;
        } 
    }
    public void backHundredDel(){
        offsetAdd = offsetAdd - 100;
        delOLI = [SELECT id, Selected__c, Order__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, 
                  Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c FROM Order_Line_Item__c WHERE Shipment__c = : recordId LIMIT 100 OFFSET :offsetAdd];
        for(Order_Line_Item__c oli : delOLI){ oli.selected__c = false;
        } 
    }
    public void nextHundredAdd(){
        offsetAdd = offsetAdd + 100;
        addOLI = [SELECT id, Selected__c, Order__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, 
                  Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c FROM Order_Line_Item__c 
                  WHERE Order__c IN : ordIds AND Shipment__c = null LIMIT 100 OFFSET :offsetAdd];
        for(Order_Line_Item__c oli : addOLI){ oli.selected__c = false;
        } 
    }
    public void backHundredAdd(){
        offsetAdd = offsetAdd - 100;
        addOLI = [SELECT id, Selected__c, Order__c, ProductID__c, Qty_Ordered__c, Length_Feet__c, Length_Inches__c, Total_Length_in_Inches__c, Total_Estimated_Weight__c, 
                  Order_Line_Description__c, ProductID__r.Sub_Family_1__c,Product_Sub_Family_1__c, Invoiced__c FROM Order_Line_Item__c 
                  WHERE Order__c IN : ordIds AND Shipment__c = null LIMIT 100 OFFSET :offsetAdd];
        for(Order_Line_Item__c oli : addOLI){  oli.selected__c = false;
        } 
    }
    public pagereference addOLIs(){
        step = 0;
        List<Order_Line_Item__c> olisToAdd = new List<Order_Line_Item__c>();
        for(Order_Line_Item__c oli : addOLI){
            if(oli.selected__c){
                for(Shipment_Delivery_Group__c shipGroup : shipRecord.Shipment_Delivery_Groups__r){
            		if(shipGroup.Order__c == oli.Order__c)
                		oli.Shipment_Delivery_Group__c = shipGroup.Id;
                }
                oli.Shipment__c = recordId;
                olisToAdd.add(oli);
            }
        }
        if(olisToAdd.size()>0)
            update olisToAdd;
        
        return new PageReference('/'+ recordId);
        
    }
    public pagereference skipAdd(){
        return new PageReference('/'+ recordId);     
    }
    
    

}