@isTest
public with sharing class InventoryDataExcelControllerTest {
    @isTest
    static void  testInventoryController(){
        Pagereference page = page.inventoryDataExcelPage;
        Test.setCurrentPage(page);
        InventoryDataExcelPageController controller = new InventoryDataExcelPageController();

    }
}