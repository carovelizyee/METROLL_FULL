/**
 * Created by cveli on 11/10/2025.
 */

public with sharing class stockInventoryController {

    @AuraEnabled(Cacheable=true)
    public static List<Material__c> getMaterials() {
        return [
                SELECT Id,
                        Name,
                        Product_Catalog_Name__c,
                        Product_Catalog_Name__r.Name,
                        valueQtyOnHand__c,
                        Product_Catalog_Name__r.Family,
                        Product_Catalog_Name__r.Sub_Family_1__c,
                        Product_Catalog_Name__r.Description,
                        Product_Catalog_Name__r.Color__c
                FROM Material__c
                WHERE Product_Catalog_Name__r.IsActive = TRUE
                AND RecordType.Name = 'Product'
                AND Outsourced_Product__c = FALSE
                AND  (NOT Product_Catalog_Name__r.Family LIKE '%COIL%')
                AND  (NOT Product_Catalog_Name__r.Family LIKE '%SERVICES%')
                ORDER BY Name
        ];
    }

    @AuraEnabled
    public static String inventoryAdjustments(String adjustments) {

        System.debug('inventoryAdjustments called with adjustments' );
        System.debug(adjustments);


        List<stockInventoryController.adjustment> adjustmentsList = (List<stockInventoryController.adjustment>) JSON.deserializeStrict(adjustments, List<stockInventoryController.adjustment>.class);
        System.debug(adjustmentsList);
        if(adjustmentsList.size()>0) {
            System.debug('Number of adjustments to process: ' + adjustmentsList.size());
            List<Inventory_Adjustment__c> inventoryAdjustmentsToInsert = new List<Inventory_Adjustment__c>();

            for(adjustment adj : adjustmentsList) {
                System.debug('Processing adjustment for Id: ' + adj.id + ' with enteredQty: ' + adj.enteredQty);
                Inventory_Adjustment__c inventoryAdjustment = new Inventory_Adjustment__c();
                inventoryAdjustment.Product_Name__c = adj.id;
                inventoryAdjustment.Adjustment_Quantity__c = adj.enteredQty;
                inventoryAdjustment.Adjustment_Date__c = Date.today();
                inventoryAdjustment.Adjustment_Reason__c = '(+) Customer Order Line';
                inventoryAdjustment.Adjustment_Description__c = 'Adjustment made via Stock Inventory Lightning Component';
                inventoryAdjustmentsToInsert.add(inventoryAdjustment);
            }

            if(inventoryAdjustmentsToInsert.size()>0) {
                insert inventoryAdjustmentsToInsert;
                System.debug('Inserting ' + inventoryAdjustmentsToInsert.size() + ' Inventory_Adjustment__c records.');
                return  'Successfully inserted ' + inventoryAdjustmentsToInsert.size() + ' inventory adjustments.';
            } else {
                System.debug('No Inventory_Adjustment__c records to insert.');
                return 'No inventory adjustments to insert.';
            }


        }
        else {
            System.debug('No adjustments to process.');
            return 'No adjustments to process';
        }


    }


    public class adjustment {
        public String id;
        public Decimal enteredQty;
    }


}