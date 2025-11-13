/**
 * Created by cveli on 2/19/2025.
 * article: https://techdicer.com/keep-selected-rows-in-lwc-datatable-pagination/
 */


import { LightningElement, wire, api } from 'lwc';
import { FlowAttributeChangeEvent } from 'lightning/flowSupport';
import retrieveAccounts from '@salesforce/apex/OrderItemController.retrieveAccounts';
import getOrderLineItems from '@salesforce/apex/OrderItemController.getOrderLineItems';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const columns = [
        { label: 'Order', fieldName: 'Sort_Order__c', initialWidth: 20 },
        { label: 'Name', fieldName: 'Name', initialWidth: 100 },
        { label: 'Family', fieldName: 'Product_Family__c', initialWidth: 100 },
        { label: 'Item Ordered', fieldName: 'valMaterial_Name__c',initialWidth: 150 },
        { label: 'Description', fieldName: 'Order_Line_Description__c' },
        { label: 'Qty Ordered', fieldName: 'Qty_Ordered__c', initialWidth: 100 },
        { label: 'Sales Price', fieldName: 'Sales_Price__c', initialWidth: 100 },
        { label: 'Line Item Total', fieldName: 'Line_Item_Total__c', initialWidth: 100 }
    ];

export default class SelectedRowsPersistentPaginationLWC extends LightningElement {
    //@api orderId = '8013J000001ESAeQAO';

    @api orderId;
    @api selectedRows = [];
    @api selectedRowsOutsource =[]
    @api selectedRowsCount=0;
    @api itemsAlreadySelectedCount ;
    @api selectedItemIds = [];
    @api productType;
    maxSelectedRowsCount = 20;
    page = 1; //initialize 1st page
    items = []; //contains all the records.
    data = []; //data  displayed in the table
    columns; //holds column info.
    startingRecord = 1; //start record position per page
    endingRecord = 0; //end record position per page
    pageSize = 10; //default value we are assigning
    totalRecountCount = 0; //total record count received from all retrieved records
    totalPage = 0; //total number of page is needed to display all records
    Title;
    norecordfound = false;


    @wire(getOrderLineItems,{ orderId: '$orderId', productType: '$productType', limitRows: '$itemsAlreadySelectedCount' })
    wiredOrderItems({ error, data }) {
        if (data) {
            console.log('this.itemsAlreadySelectedCount');
            console.log(this.itemsAlreadySelectedCount);
            /*console.log('this.productType');
            console.log(this.productType);*/
            /*console.log('data');
            console.log(JSON.stringify(data));*/
            this.items = data;
            this.totalRecountCount = data.length;
            this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
            //here we slice the data according page size
            this.data = this.items.slice(0, this.pageSize);
            this.endingRecord = Math.min(this.totalRecountCount, this.totalPage);
            this.columns = columns;
            this.error = undefined;
            this.norecordfound = this.totalRecountCount === 0;

            console.log(this.norecordfound);
            if(this.itemsAlreadySelectedCount >20) {
                this.Title = "The maximum of 20 items has been already selected, if you need to add more items run the process again, please click next to continue";
                this.norecordfound = true;
            }
            else if(this.norecordfound){
                this.Title = "There are no " + this.productType + " items available, please click next to continue";
            }
            else{
                this.Title = "Please select the "+ (this.productType=="outsource"?"oursource/accesories":this.productType) +" items for this PO";
            }
        } else if (error) {
            this.error = error;
            this.data = undefined;
            this.showToast(this.error, 'Error', 'Error'); //show toast for error
        }
    }


    //press on previous button this method will be called
    previousHandler() {
        if (this.page > 1) {
            this.page = this.page - 1;
            this.displayRecordPerPage(this.page);
        }
    }

    //press on next button this method will be called
    nextHandler() {
        if ((this.page < this.totalPage) && this.page !== this.totalPage) {
            this.page = this.page + 1;
            this.displayRecordPerPage(this.page);
        }
    }

    //this method displays records page by page
    displayRecordPerPage(page) {

        this.startingRecord = ((page - 1) * this.pageSize);
        this.endingRecord = (this.pageSize * page);

        this.endingRecord = (this.endingRecord > this.totalRecountCount)
            ? this.totalRecountCount : this.endingRecord;

        this.data = this.items.slice(this.startingRecord, this.endingRecord);

        //increment by 1 to display the startingRecord count,
        //so for 2nd page, it will show "Displaying 6 to 10 of 23 records. Page 2 of 5"
        this.startingRecord = this.startingRecord + 1;
        this.template.querySelector('[data-id="datatable"]').selectedRows = this.selectedRows;
    }

    handleRowSelection(event) {
        console.log('handleRowSelection');
        console.log(event.detail.selectedRows);
        console.log('selectedRows==> ' + JSON.stringify(this.selectedRows));
        console.log('selectedRowsCount==> ' + this.selectedRowsCount);

        console.log(this.selectedRowsCount + event.detail.selectedRows.length);


        /*const invalidRows = event.detail.selectedRows.filter(row => row.Sales_Price__c === 0);
        if (invalidRows.length > 0) {
            this.showToast('You cannot select items with a Sales Price of 0.', 'Warning', 'warning');
            this.template.querySelector('[data-id="datatable"]').selectedRows = this.selectedRows;
            return;
        }*/

        if((this.selectedRowsCount + event.detail.selectedRows.length) > this.maxSelectedRowsCount){
            this.showToast('The maximum of '+this.maxSelectedRowsCount+' items has been already selected, if you need to add more items run the process again, please click next to continue.','Warning',  'warning');
            this.template.querySelector('[data-id="datatable"]').selectedRows = this.selectedRows;
            return;
        }
        else {
            let updatedItemsSet = new Set();
            // List of selected items we maintain.
            let selectedItemsSet = new Set(this.selectedRows);
            // List of items currently loaded for the current view.
            let loadedItemsSet = new Set();

            this.data.map((ele) => {
                loadedItemsSet.add(ele.Id);
            });

            if (event.detail.selectedRows) {
                event.detail.selectedRows.map((ele) => {
                    updatedItemsSet.add(ele.Id);
                });

                // Add any new items to the selectedRows list
                updatedItemsSet.forEach((id) => {
                    if (!selectedItemsSet.has(id)) {
                        selectedItemsSet.add(id);
                    }
                });
            }

            loadedItemsSet.forEach((id) => {
                if (selectedItemsSet.has(id) && !updatedItemsSet.has(id)) {
                    // Remove any items that were unselected.
                    selectedItemsSet.delete(id);
                }
            });

            this.selectedRows = [...selectedItemsSet];
            this.selectedRowsCount = this.selectedRows.length + this.itemsAlreadySelectedCount;
            console.log('selectedRows==> ' + JSON.stringify(this.selectedRows));
            console.log('selectedRowsCount==> ' + this.selectedRowsCount);
        }
    }

    showToast(message, variant, title) {
        window.alert(message);
       /* const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
            mode: 'dismissable'
        });
        this.dispatchEvent(event);*/
    }
}