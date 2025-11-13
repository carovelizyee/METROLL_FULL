public class ProductTriggerHandler {
/**
* @description : calcualteProductWeightPerUM : This function calculates the product weight per UM with given formula. 
*                If feed Girth field [on Add New/ Edit Products page] has value filled, then we have to use this field value on the place of width (derived from Raw Material Assigned.Width) in the Weight per UM calculation formula.
that means,
if Feed Girth == empty then, formula applicable for calculation will be 
Weight per UM = Gauge Thickness in Inches (Raw Material Assigned.Gauge) * 40.8 (constant) * (Raw Material Assigned.Width)/12)

Or if Feed Girth == valid number, then applicable formula will be
Weight per UM = Gauge Thickness in Inches (Raw Material Assigned.Gauge) * 40.8 (constant) * (New Product.Feed Girth (For Trim Pricing Formula)  /12 )
Here Feed Girth field label is for field Name Trim_Girth__c
* @param newList 
* @param oldList 
**/
    public static void beforeInsert(List<Product2> products) {
        deactivateAllowPurchaseonPortal(products,null);
    }

    public static void beforeUpdate(List<Product2> products,Map<Id, Product2> oldProducts) {
        deactivateAllowPurchaseonPortal(products,oldProducts);
    }

    public static void deactivateAllowPurchaseonPortal(List<Product2> products,Map<Id, Product2> oldProducts) {
        for( Product2 product : products) {
            if(product.IsActive == false){
                 if(oldProducts==null  || product.IsActive != oldProducts.get(product.Id).IsActive) {
                     product.Allowed_to_Purchase_on_the_Portal__c = false;
                 }
            }
        }

    }
    public static void calcualteProductWeightPerUM(List<Product2> newList,Map<Id, Product2> oldList) {

        Set<Id> matIds = new Set<Id>();
        for (Product2 prod : newList) {
            if (prod.Raw_Material_Assigned__c != null) {
                matIds.add(prod.Raw_Material_Assigned__c);
            }
        }
        if (matIds.size() > 0) {
            Map<Id, Material__c> rawMaterialAssignedDataMap = new Map<Id, Material__c>();
            for (Material__c mat : [
                    SELECT id, Name, Coil_Gauge__c, Coil_Width__c
                    FROM Material__c
                    WHERE Id IN :matIds
            ]) {
                rawMaterialAssignedDataMap.put(mat.id, mat);
            }
            Map<String, Gauge_Thickness__c> gaugeThicknessMasterMap = new Map<String, Gauge_Thickness__c>();
            for (Gauge_Thickness__c gauge : [SELECT id, Name, Thickness_In_Inch__c FROM Gauge_Thickness__c]) {
                gaugeThicknessMasterMap.put(gauge.name, gauge);
            }

            for (Product2 prod : newList) {
                if (prod.Family != 'ACCESSORIES') {
                    Double weightPerUM;
                    if (prod.Raw_Material_Assigned__c != null && rawMaterialAssignedDataMap.get(prod.Raw_Material_Assigned__c) != null &&
                            rawMaterialAssignedDataMap.get(prod.Raw_Material_Assigned__c).Coil_Gauge__c != null &&
                            rawMaterialAssignedDataMap.get(prod.Raw_Material_Assigned__c).Coil_Width__c != null) {
                        Material__c mat = rawMaterialAssignedDataMap.get(prod.Raw_Material_Assigned__c);
                        Gauge_Thickness__c gaugeThick = new Gauge_Thickness__c();
                        if (gaugeThicknessMasterMap != null && mat != null && mat.Coil_Gauge__c != null && gaugeThicknessMasterMap.get(mat.Coil_Gauge__c) != null) {
                            gaugeThick = gaugeThicknessMasterMap.get(mat.Coil_Gauge__c);
                            if (prod.Trim_Girth__c != null && prod.Trim_Girth__c > 0) {
                                weightPerUM = gaugeThick.Thickness_In_Inch__c * 40.8 * (prod.Trim_Girth__c / 12);
                                System.debug('Thickness_In_Inch__c ' + gaugeThick.Thickness_In_Inch__c);
                                System.debug('Trim_Girth__c ' + prod.Trim_Girth__c);
                                System.debug('weightPerUM ' + weightPerUM);
                            } else {
                                if (mat.Coil_Width__c != 'N/A')
                                    weightPerUM = gaugeThick.Thickness_In_Inch__c * 40.8 * (Double.valueOf(mat.Coil_Width__c) / 12);
                                System.debug('Thickness_In_Inch__c ' + gaugeThick.Thickness_In_Inch__c);
                                System.debug('Coil_Width__c ' + mat.Coil_Width__c);
                                System.debug('weightPerUM ' + weightPerUM);
                            }
                        }
                    }
                    if (weightPerUM != null)
                        prod.Weight_per_UM__c = weightPerUM;
                }
            }
        }
    }
}