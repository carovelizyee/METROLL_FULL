import { LightningElement, api, wire, track } from 'lwc';
import generateData from '@salesforce/apex/InventoryHelper.internalDataExecuteBatch';
import getData from '@salesforce/apex/InventoryHelper.getDataRecords';
import { NavigationMixin } from 'lightning/navigation';
const combinedColumns = [
    { label: 'Name', fieldName: 'simplifiedName', type: 'text',hideDefaultActions: true, wrapText:true ,sortable: "true" },
    { label: 'LF at Metroll', fieldName: 'lfAtMetroll', type: 'number',hideDefaultActions: true ,sortable: "true"},
    { label: 'Ready to Ship Local', fieldName: 'readyToShipLocal', type: 'number',hideDefaultActions: true, wrapText:true  ,sortable: "true"},
    { label: 'Pending Production', fieldName: 'pendingProduction', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'Total', fieldName: 'Total', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'Currently Avail @Metroll', fieldName: 'currentlyAvailabletoMetroll', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'Reorder Amt', fieldName: 'reorderAmount', type: 'number', hideDefaultActions:true ,sortable: "true"},
    { label: 'averageMonthStock', fieldName: 'averageMonthStock', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'amountToReorder', fieldName: 'amountToReorder', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'reorder', fieldName: 'reorder', type: 'text',hideDefaultActions: true  ,sortable: "true"},
    { label: 'Min At Metroll Floor', fieldName: 'minimumAtMetrollFloor', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'Color', fieldName: 'color', type: 'text',hideDefaultActions: true ,sortable: "true" }
  
    
];

const pendingTimeline = [
    { label: 'Name', fieldName: 'simplifiedName', type: 'text',hideDefaultActions: true, wrapText:true  ,sortable: "true"},
      { label: 'LF at Metroll', fieldName: 'lfAtMetroll', type: 'number',hideDefaultActions: true ,sortable: "true"},
    { label: 'Ready to Ship Local', fieldName: 'readyToShipLocal', type: 'number',hideDefaultActions: true, wrapText:true ,sortable: "true" },
    { label: 'Pending Production', fieldName: 'pendingProduction', type: 'number',hideDefaultActions: true ,sortable: "true" },
    { label: 'Pending 30 days', fieldName: 'availablein30days', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'Pending 60 days', fieldName: 'availablein60days', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'Pending over 60', fieldName: 'availableAfter60', type: 'number',hideDefaultActions: true ,sortable: "true" },
    { label: 'Total', fieldName: 'Total', type: 'number',hideDefaultActions: true ,sortable: "true" },
    { label: 'Currently Avail @Metroll', fieldName: 'currentlyAvailabletoMetroll', type: 'number',hideDefaultActions: true ,sortable: "true" },
    { label: 'Reorder Amt', fieldName: 'reorderAmount', type: 'number', hideDefaultActions:true ,sortable: "true"},
    { label: 'averageMonthStock', fieldName: 'averageMonthStock', type: 'number',hideDefaultActions: true ,sortable: "true" },
    { label: 'amountToReorder', fieldName: 'amountToReorder', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'reorder', fieldName: 'reorder', type: 'text',hideDefaultActions: true  ,sortable: "true"},
    { label: 'Min At Metroll Floor', fieldName: 'minimumAtMetrollFloor', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'Color', fieldName: 'color', type: 'text',hideDefaultActions: true  ,sortable: "true"}
];
const allColumns=[
    { label: 'Name', fieldName: 'simplifiedName', type: 'text',hideDefaultActions: true, wrapText:true  ,sortable: "true"},
    { label: 'LF at Metroll', fieldName: 'lfAtMetroll', type: 'number',hideDefaultActions: true ,sortable: "true"},
    { label: 'Ready to Ship Local', fieldName: 'readyToShipLocal', type: 'number',hideDefaultActions: true, wrapText:true ,sortable: "true" },
    { label: 'Pending Production', fieldName: 'pendingProduction', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'Total', fieldName: 'Total', type: 'number',hideDefaultActions: true ,sortable: "true" },
    { label: 'Currently Avail @Metroll', fieldName: 'currentlyAvailabletoMetroll', type: 'number',hideDefaultActions: true ,sortable: "true" },
    { label: 'Reorder Amt', fieldName: 'reorderAmount', type: 'number', hideDefaultActions:true ,sortable: "true"},
    { label: 'averageMonthStock', fieldName: 'averageMonthStock', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'amountToReorder', fieldName: 'amountToReorder', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'reorder', fieldName: 'reorder', type: 'text',hideDefaultActions: true  ,sortable: "true"},
    { label: 'Min At Metroll Floor', fieldName: 'minimumAtMetrollFloor', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'Color', fieldName: 'color', type: 'text',hideDefaultActions: true  ,sortable: "true"},
    { label: 'ACT', fieldName: 'ACT', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'Delayed', fieldName: 'delayed', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'amountToRelease', fieldName: 'amountToRelease', type: 'number', hideDefaultActions:true ,sortable: "true"},
    { label: 'release', fieldName: 'release', type: 'text',hideDefaultActions: true  ,sortable: "true"}
];
const releaseAnalysis = [
    { label: 'Name', fieldName: 'simplifiedName', type: 'text',hideDefaultActions: true, wrapText:true ,sortable: "true" },
    { label: 'LF at Metroll', fieldName: 'lfAtMetroll', type: 'number',hideDefaultActions: true ,sortable: "true" },
    { label: 'ACT', fieldName: 'ACT', type: 'number',hideDefaultActions: true ,sortable: "true" },
    { label: 'Delayed', fieldName: 'delayed', type: 'number',hideDefaultActions: true  ,sortable: "true"},
    { label: 'Min At Metroll Floor', fieldName: 'minimumAtMetrollFloor', type: 'number',hideDefaultActions: true ,sortable: "true" },
    { label: 'amountToRelease', fieldName: 'amountToRelease', type: 'number', hideDefaultActions:true,sortable: "true"},
    { label: 'release', fieldName: 'release', type: 'text',hideDefaultActions: true  ,sortable: "true"}
];
export default class InventoryReviewListComponent extends NavigationMixin(LightningElement) { 
    @api recordId;
    @track data = [];
    @track onlyReorder;
    data2=[];
    @track checked;
    columnstimeline=pendingTimeline;
    @track columns2=combinedColumns;
    columnsRelease = releaseAnalysis;
    connectedCallback(){
        getData()
        .then(result=>{
            let tempRecs = [];
            result.forEach( ( record ) => {
                
                let tempRec = Object.assign( {}, record );  
                tempRecs.push( tempRec );
                
            });
            this.data=result;
        });
    
    }
    handleTogglechange(event){
        if(event.target.checked){
            getData()
            .then(result=>{
                let tempRecs2 = [];
                result.forEach( ( record ) => {
                    if(record.reorder == 'Yes'){
                        let tempRec2 = Object.assign( {}, record );  
                        tempRecs2.push( tempRec2 );
                    }
                        
                });
                this.data=tempRecs2;
            });
        }
        else{
            this.connectedCallback();
        }
    }
    handleExcelClick() {
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url:'/apex/inventoryDataExcelPage'
            }
        });
        console.log('executed');
        
    }
    handleAllColumns(event){
        if(event.target.checked){
            this.columns2=allColumns;
        }   
        else{
           this.columns2=combinedColumns;
        }
    }
    handlePending(event){
        if(event.target.checked){
      
            this.columns2 = this.columnstimeline
          
        }   
        else{
            this.columns2=combinedColumns;
        }
    }
    onGenerateData(){
        generateData().then(()=>{
            this.data=[];
            this.connectedCallback();
        });
       
    }
    doSorting(event) {
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.sortData(this.sortBy, this.sortDirection);
    }
    sortData(fieldname, direction) {
        let parseData = JSON.parse(JSON.stringify(this.data));
        // Return the value stored in the field
        let keyValue = (a) => {
            return a[fieldname];
        };
        // cheking reverse direction
        let isReverse = direction === 'asc' ? 1: -1;
        // sorting data
        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : ''; // handling null values
            y = keyValue(y) ? keyValue(y) : '';
            // sorting values based on direction
            return isReverse * ((x > y) - (y > x));
        });
        this.data = parseData;
    }    
    doSorting2(event) {
        this.sortBy2 = event.detail.fieldName;
        this.sortDirection2 = event.detail.sortDirection;
        this.sortData2(this.sortBy2, this.sortDirection2);
    }
    sortData2(fieldname, direction) {
        let parseData = JSON.parse(JSON.stringify(this.data));
        // Return the value stored in the field
        let keyValue = (a) => {
            return a[fieldname];
        };
        // cheking reverse direction
        let isReverse = direction === 'asc' ? 1: -1;
        // sorting data
        parseData.sort((x, y) => {
            x = keyValue(x) ? keyValue(x) : ''; // handling null values
            y = keyValue(y) ? keyValue(y) : '';
            // sorting values based on direction
            return isReverse * ((x > y) - (y > x));
        });
        this.data = parseData;
    }    
    
}