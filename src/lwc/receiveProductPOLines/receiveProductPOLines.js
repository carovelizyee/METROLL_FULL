/**
 * Created by cveli on 2/19/2025.
 * article: https://techdicer.com/keep-selected-rows-in-lwc-datatable-pagination/
 */


import {LightningElement, wire, api} from 'lwc';
import {FlowAttributeChangeEvent, FlowNavigationNextEvent} from 'lightning/flowSupport';
import getOrderLineItems from '@salesforce/apex/PurchaseOrderItemsController.getOrderLineItems';
import {ShowToastEvent} from 'lightning/platformShowToastEvent';

const columns = [
    {label: 'Name', fieldName: 'Name', initialWidth: 100},
    {label: 'Material Name', fieldName: 'Material_Name_fx__c', initialWidth: 200},
    {label: 'Qty', fieldName: 'NET_Qty_on_Order__c', initialWidth: 120},
    {label: 'Num of Pieces', fieldName: 'NumOfPiecesToReceive__c', initialWidth: 120},
    /*        { label: 'NET Qty on Order', fieldName: 'NET_Qty_on_Order__c', initialWidth: 80 }, in Prod is marked for deletion*/
    {label: 'Received Qty', fieldName: 'value_QtyReceived__c', type: 'number', editable: true, initialWidth: 150},
    /*{ label: 'Unit Price', fieldName: 'Unit_Price__c', initialWidth: 80 },*/
    {label: 'U/M', fieldName: 'U_M__c', initialWidth: 50},
    /*{ label: 'Amount', fieldName: 'Line_Item_Total__c', initialWidth: 80 },*/
    {label: 'Description', fieldName: 'Description__c', wrapText: false},
    {label: 'PO Line Status', fieldName: 'PO_Line_Status__c', initialWidth: 80}

];
const columnsNoPieces = [
    {label: 'Name', fieldName: 'Name', initialWidth: 100},
    {label: 'Material Name', fieldName: 'Material_Name_fx__c', initialWidth: 200},
    {label: 'Qty', fieldName: 'NET_Qty_on_Order__c', initialWidth: 120},
    {label: 'Received Qty', fieldName: 'value_QtyReceived__c', type: 'number', editable: true, initialWidth: 150},
    {label: 'U/M', fieldName: 'U_M__c', initialWidth: 50},
    {label: 'Description', fieldName: 'Description__c', wrapText: false},
    {label: 'PO Line Status', fieldName: 'PO_Line_Status__c', initialWidth: 80}
];

export default class SelectedRowsPersistentPaginationLWC extends LightningElement {
    //@api orderId = '8013J000001ESAeQAO';
    @api purchaseOrderId;
    @api selectedRows = [];
    @api selectedPOItems = [];
    @api availableActions = [];
    @api selectedProductPOLines = [];
    containsNumOfPieces = false;
    disabledFlowNext = true;
    page = 1; //initialize 1st page
    items = []; //contains all the records.
    data = []; //data  displayed in the table
    draftValues = []; // Add this to handle inline editing
    columns; //holds column info.
    startingRecord = 1; //start record position per page
    endingRecord = 0; //end record position per page
    pageSize = 10; //default value we are assigning
    totalRecountCount = 0; //total record count received from all retrieved records
    totalPage = 0; //total number of page is needed to display all records
    messages = '';


    @wire(getOrderLineItems, {purchaseOrderId: '$purchaseOrderId'})
    wiredOrderItems({error, data}) {
        if (data) {
            // Add receivedQtyClass to each item based on selection
            this.items = data.map(item => ({
                ...item,
                receivedQtyClass: this.selectedRows.includes(item.Id) ? 'slds-is-required' : ''
            }));
            console.log('this.items');
            console.log(this.items);
            this.totalRecountCount = data.length;
            this.totalPage = Math.ceil(this.totalRecountCount / this.pageSize);
            //here we slice the data according page size
            this.data = this.items.slice(0, this.pageSize);
            this.endingRecord = this.pageSize;
            this.columns = columns;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.data = undefined;
            this.messages = 'Error loading data:' + this.error;
            console.log(this.error); //show toast for error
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

        this.data = this.items.slice(this.startingRecord, this.endingRecord).map(item => ({
            ...item,
            receivedQtyClass: this.selectedRows.includes(item.Id) ? 'slds-is-required' : ''
        }));

        //increment by 1 to display the startingRecord count,
        //so for 2nd page, it will show "Displaying 6 to 10 of 23 records. Page 2 of 5"
        this.startingRecord = this.startingRecord + 1;
        this.template.querySelector('[data-id="datatable"]').selectedRows = this.selectedRows;
    }

    handleRowSelection(event) {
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

        // Update the data with required field styling
        this.data = this.data.map(item => ({
            ...item,
            receivedQtyClass: this.selectedRows.includes(item.Id) ? 'slds-is-required' : ''
        }));

        // Update items array as well
        this.items = this.items.map(item => ({
            ...item,
            receivedQtyClass: this.selectedRows.includes(item.Id) ? 'slds-is-required' : ''
        }));
        console.log('selectedRows==> ' + JSON.stringify(this.selectedRows));
    }

    // Handle cell value changes
    handleCellChange(event) {
        console.log('handleCellChange');
        console.log('this.selectedRows');
        console.log(this.selectedRows);
        /*console.log('this.data');
        console.log(JSON.stringify(this.data));*/
        console.log('eventdraftValues==> ' + JSON.stringify(event.detail.draftValues));
        const eventDraftValues = event.detail.draftValues;
        console.log('all draftvalues');
        console.log(this.draftValues);
        //this.draftValues = draftValues;

        //if the user enters a quantity, it will select automatically
        const selectedRowsSet = new Set(this.selectedRows);
        const newSelectedRows = [...this.selectedRows];
        let rowsUpdated = false;
        eventDraftValues.forEach(draft => {
            // Verify draft has required properties
            if (!draft.Id || !this.data.some(record => record.Id === draft.Id)) {
                return; // Skip invalid drafts
            }

            // Check if has value and not selected

            const hasValue = draft.value_QtyReceived__c !== undefined &&
                draft.value_QtyReceived__c !== null &&
                draft.value_QtyReceived__c !== '';

            if (hasValue && !selectedRowsSet.has(draft.Id)) {
                newSelectedRows.push(draft.Id);
                rowsUpdated = true;

                // Optional: Find the record name for better messaging
                const record = this.data.find(r => r.Id === draft.Id);
            }
        });

        if (rowsUpdated) {
            this.selectedRows = newSelectedRows;
        }

        console.log('rowsUpdated');
        console.log(rowsUpdated);
        //Validate that Qty is valid
        eventDraftValues.forEach(draft => {
            const record = this.data.find(item => item.Id === draft.Id);

            console.log(record);
            console.log(JSON.stringify(record));
            if (record && draft.value_QtyReceived__c) {
                const receivedQty = parseFloat(draft.value_QtyReceived__c);
                if (record.UseNumOfPieces__c && !Number.isInteger(receivedQty)) {
                    this.showToast('[' + receivedQty + '] is invalid for item [' + record.Name + ']. Please enter a whole number (like 1, 2, 3) instead of a decimal (like 1.5 or 2.3)',
                        'error', 'Error');
                }

                let qtyOrdered;


                if (record.NumOfPiecesToReceive__c != null) {
                    qtyOrdered = parseFloat(record.NumOfPiecesToReceive__c);
                } else {
                    qtyOrdered = parseFloat(record.NET_Qty_on_Order__c);

                }

                console.log('qtyOrdered');
                console.log(qtyOrdered);
                console.log('receivedQty');
                console.log(receivedQty);
                console.log(record.NumOfPiecesToReceive__c != null)
                console.log(record.NumOfPiecesToReceive__c != undefined)

                // Validate that receivedQty is not greater than NET_Qty_on_Order__c
                if (receivedQty > qtyOrdered) {
                    console.log('Received Qty Ordered');
                    console.log(receivedQty > qtyOrdered);
                    // Show error message

                    this.showToast('Received Quantity [' + receivedQty + '] cannot be greater than Ordered Quantity [' + qtyOrdered + '] for item [' + record.Name + ']',
                        'error', 'Error');


                    // Reset the value to either previous value or max allowed (NET_Qty_on_Order__c)
                    draft.value_QtyReceived__c = qtyOrdered;
                }
            }
        });


        //this.draftValues = eventDraftValues;
        //this.draftValues = [...eventDraftValues];
        // noinspection RedundantIfStatementJS
        /*if(this.selectedRows && this.selectedRows.length>0) {
            this.disabledFlowNext = false;
        }
        else{
            this.disabledFlowNext = true;
        }*/
    }

    saveSelectedQtys(event) {
        console.log('saveSelectedQtys');
        console.log('draftValues==> ' + JSON.stringify(event.detail.draftValues));
        console.log('selectedRows==> ' + JSON.stringify(this.selectedRows));
        const eventDraftValues = event.detail.draftValues;

        const selectedRowsSet = new Set(this.selectedRows);
        let message = '';

        eventDraftValues.forEach(draft => {
            if (selectedRowsSet.has(draft.Id)) {
                const record = this.data.find(item => item.Id === draft.Id);

                console.log('record');
                console.log(JSON.stringify(record));
                console.log(JSON.stringify(record.NumOfPiecesToReceive__c));
                console.log(record.NumOfPiecesToReceive__c);
                if (!record) {
                    console.warn('Record not found for ID: ${draft.Id}');
                    return;
                }

                const receivedQty = parseFloat(draft.value_QtyReceived__c);

                if (record.UseNumOfPieces__c && !Number.isInteger(receivedQty)) {
                    message = message + record.Name + ' has an invalid quantity [' + draft.value_QtyReceived__c + '] \n';
                }

                let qtyOrdered;
                if (record.NumOfPiecesToReceive__c == undefined || record.NumOfPiecesToReceive__c == null) {
                    qtyOrdered = parseFloat(record.NET_Qty_on_Order__c);
                } else {
                    qtyOrdered = parseFloat(record.NumOfPiecesToReceive__c);
                }

                console.log('receivedQty');
                console.log(receivedQty);
                console.log('qtyOrdered');
                console.log(qtyOrdered);


                if (receivedQty > qtyOrdered) {
                    message = message + record.Name + ' has an invalid quantity [' + draft.value_QtyReceived__c + '] \n';
                }
            }
        });

        if (message === '') {
            //[{"receivedQty":"23","Id":"a0UOv000006DcLoMAK"},{"receivedQty":"34","Id":"a0UOv000006DcNNMA0"}]
            console.log('this.selectedProductPOLines--');

            //this.selectedPOItems = eventDraftValues;
            //this.selectedProductPOLines = eventDraftValues;

            const draftValuesMap = new Map(eventDraftValues.map(draft => [draft.Id, draft]));

            // Merge the fields from eventDraftValues into the corresponding records in this.data
            this.selectedProductPOLines = this.data
                .filter(record => draftValuesMap.has(record.Id))
                .map(record => {
                    const draft = draftValuesMap.get(record.Id);
                    console.log('draft');
                    console.log(JSON.stringify(draft));
                    if (draft.value_QtyReceived__c !== 0 &&
                        draft.value_QtyReceived__c !== null &&
                        draft.value_QtyReceived__c !== undefined &&
                        draft.value_QtyReceived__c !== "0" &&
                        draft.value_QtyReceived__c !== "") {
                        return {
                            ...record,
                            value_QtyReceived__c: parseFloat(draft.value_QtyReceived__c)
                        }
                    }
                }).filter(record => record !== undefined);
            /*this.selectedProductPOLines = this.data
                .filter(record => draftValuesMap.has(record.Id))
                .map(record => {
                    const draft = draftValuesMap.get(record.Id);
                    return {
                        ...record,
                        value_QtyReceived__c: parseFloat(draft.value_QtyReceived__c)
                    };
                })
                .filter(record => {
                    console.log('record.value_QtyReceived__c')
                    console.log(record.value_QtyReceived__c)
                    const qty = record.value_QtyReceived__c;
                    return qty !== null && qty !== 0;
                });*/

            console.log('this.selectedPOItems -- begin');
            console.log(JSON.stringify(this.selectedProductPOLines));
            console.log(this.selectedProductPOLines);
            console.log('this.selectedPOItems -- end');
            //console.log(JSON.stringify(this.selectedPOItems));

            /*console.log('this.data');
            console.log(this.data);
            console.log(JSON.stringify(this.data));*/
            if (this.selectedProductPOLines.length > 0) {
                this.nextStepOntheFlow();
            } else {
                this.showToast('Please enter at least one quantity', 'error', 'No items selected');
            }
        } else {
            this.showToast(message, 'error', 'Invalid quantities');
        }


        /*this.draftValues = draftValues;

        // Validate if selected rows have receivedQty
        const invalidRows = draftValues.filter(draft => {
            return this.selectedRows.includes(draft.Id) &&
                (draft.receivedQty === undefined || draft.receivedQty === null || draft.receivedQty === '');
        });
        console.log('Invalid Rows1==> ' + JSON.stringify(invalidRows));
        if (invalidRows.length > 0) {
            console.log('Invalid Rows2==> ' + JSON.stringify(invalidRows));
            this.messages = 'Received Quantity is required for selected rows';
        }
        else{
            this.disabledFlowNext = false;
        }*/
    }

    showToast(message, variant, title) {
        window.alert(message);
        /*const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
            mode: 'dismissable'
        });
        this.dispatchEvent(event);*/
    }

    async nextStepOntheFlow() {
        //const response = await updateInitialRecords({opportunityId: this.opportunityId, orderId: this.orderId, internalDeliveryNotes: this.internalDeliveryNotes});
        //console.log('response = ', response);
        // check if NEXT is allowed on this screen
        if (this.availableActions.find((action) => action === 'NEXT')) {
            // navigate to the next screen
            const navigateNextEvent = new FlowNavigationNextEvent();
            this.dispatchEvent(navigateNextEvent);
        }
    }

    get isPreviousDisable() {
        return this.page === 1;
    }

    // Getter for Next button disabled state
    get isNextDisable() {
        return this.page === this.totalPage;
    }

    handleReceiveAll() {

        const userConfirmed = window.confirm('Are you sure you want to mark all items as received?\nAny previously entered quantities will be lost.');

        if (!userConfirmed) {
            // Exit if the user cancels
            return;
        }

        // Logic to mark all items as received
        this.selectedProductPOLines = this.data.map(item => {
            const quantity = item.NumOfPiecesToReceive__c != null && item.NumOfPiecesToReceive__c != undefined
                ? parseFloat(item.NumOfPiecesToReceive__c)
                : parseFloat(item.NET_Qty_on_Order__c);

            return {
                ...item,
                value_QtyReceived__c: quantity // Set the proper quantity
            };
        });

        this.nextStepOntheFlow();
        // Optionally, display a success message
        /*this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'All items have been updated to the proper quantity.',
                variant: 'success',
            })
        );*/
    }

}