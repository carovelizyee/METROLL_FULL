public class FlowMapClass {
    @AuraEnabled
    public string key; //Map key == Product to Manufacture
    
    @AuraEnabled
    public string workOrderID; //Map value == Work Order Number

    public FlowMapClass(){}

}