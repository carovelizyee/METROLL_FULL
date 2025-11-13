public class ProductBackfill 
    implements Database.Batchable<sObject>{
    public final String Query;
    
    public ProductBackfill(String q){
        Query=q; 
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator(query);
    }    
    public void execute(Database.BatchableContext info, List<Product2> scope){
        Set<Id> prodIds = new Set<Id>();
        for(Product2 pro : scope){ 
            prodIds.add(pro.id);
        } 
        CoilRequirementTriggerHandler.forceUpdateProduct(prodIds,'Update');
    }     
    public void finish(Database.BatchableContext info){     
    } 

}