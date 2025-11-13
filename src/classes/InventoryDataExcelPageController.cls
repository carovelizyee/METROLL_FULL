public with sharing class InventoryDataExcelPageController {
   public list<inventoryHelper.internalData> listData{get;set;}
   public string filename {get;set;}
   public inventoryDataExcelPageController(){
    listData = inventoryHelper.getData();
    filename = 'InventoryDetail-'+date.today()+'.xls';
   }
}