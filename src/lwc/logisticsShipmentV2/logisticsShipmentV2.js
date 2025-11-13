import { LightningElement,track, api, wire} from 'lwc';
import getStarted from '@salesforce/apex/LogisticsShipmentControllerV2.getStarted';
import getStartedLastWeek from '@salesforce/apex/LogisticsShipmentControllerV2.getStartedLastWeek';
//import getStartedCustomDates from '@salesforce/apex/LogisticsShipmentControllerV2.getStartedCustomDates';
import getColumnNames from '@salesforce/apex/LogisticsShipmentControllerV2.getColumnNames';
import acceptGroupings from '@salesforce/apex/LogisticsShipmentControllerV2.acceptGroupings';
import getShipmentFieldSet from '@salesforce/apex/LogisticsShipmentControllerV2.getShipmentFieldSet';
import cancelShipments from '@salesforce/apex/LogisticsShipmentControllerV2.cancelShipments';
import cancelFreights from '@salesforce/apex/LogisticsShipmentControllerV2.cancelFreights';
import afterLastTruck from '@salesforce/apex/LogisticsShipmentControllerV2.afterLastTruck';


export default class LogisticsShipmentV2 extends LightningElement {

    stage = 0;
    subStage = 0;
    columns = [];
    @track shipmentFields = [];
    @track ordersThisWeek = [];
    @track ordersNext5Weeks = [];
    @track orders1WeekAway = [];
    @track orders2WeeksAway = [];
    @track orders3WeeksAway = [];
    @track orders4WeeksAway = [];
    @track orders5WeeksAway = [];
    @track ordersLastWeek = [];
    @track ordersCustomDates = [];
    @track selectionOrdersThisWeek = [];
    @track selectionOrders1WeekAway = [];
    @track selectionOrders2WeeksAway = [];
    @track selectionOrders3WeeksAway = [];
    @track selectionOrders4WeeksAway = [];
    @track selectionOrders5WeeksAway = [];
    @track selectionOrdersLastWeek = [];
    @track selectionOrdersCustomDates = [];
    selectionIdsThisWeek = [];
    selectionIds1WeekAway = [];
    selectionIds2WeeksAway = [];
    selectionIds3WeeksAway = [];
    selectionIds4WeeksAway = [];
    selectionIds5WeeksAway = [];
    selectionIdsLastWeek = [];
    selectionIdsCustomDates = [];
    @api isLoading = false;
    startButtonClicked = '';
    startDate = null;
    endDate = null;
    dateRangeError = false;
    
    selectionsFromAllTables = [];
    truckOrderMappingThis = [];
    position = 0;
    isSuccess = true;
    delOLI = [];
    insertTasks = [];
    insertFreights = [];
    insertShipments = [];
    updateShipment = '';
    displayRelatedOrders = [];
    completedShipment = [];
    tempOrdersThisWeek = [];
    tempOrdersNext5Weeks = [];
    

    // done
    connectedCallback() {
        
        getColumnNames()
        .then((data) =>{
            let fieldSet = JSON.parse(data);
            this.columns.push({label: "Truck Group", fieldName: "Truck_Group__c", editable: true, initialWidth: 120});
            this.columns.push({label: "Order Number", fieldName: "OrderURL", initialWidth: 110, type: "url", typeAttributes: { label: { fieldName: "OrderNumber" }, target: "_blank"} });
            this.columns.push({label: "Account ID", fieldName: "AccountURL", initialWidth: 230, type: "url", typeAttributes: { label: { fieldName: "AccountName" }, target: "_blank"} });
            for (let index = 0; index < fieldSet.length; index++) {
                this.columns.push({label : Object.keys(fieldSet[index])[0], fieldName : Object.values(fieldSet[index])[0]});
            }
        })
        .catch(error => {
            console.error(error);
        })
    }
    // done
    getStarted() {
        this.startButtonClicked = 'getStarted';
        
        getStarted()
        .then(result => {

            if(result) {

                if(result.ordersThisWeek){
                    this.sortOrdersThisWeekIntoTables(result.ordersThisWeek);
                }

                if(result.ordersNext5Weeks){
                    this.sortOrdersNext5WeeksIntoTables(result.ordersNext5Weeks);
                }

                this.stage = 1;
            }
        })
        .catch(error => {
            console.error(error);
        })

    }
    // done
    getStartedLastWeek() {
        this.startButtonClicked = 'getStartedLastWeek';
        console.log(this.startButtonClicked);

        getStartedLastWeek()
        .then(result => {

            if(result) {

                if(result.ordersThisWeek){
                    this.sortOrdersThisWeekIntoTables(result.ordersThisWeek);
                }

                if(result.ordersLastWeek ){
                    this.sortOrdersLastWeekIntoTables(result.ordersLastWeek);
                }

                this.stage = 2;
            }
        })
        .catch(error => {
            console.error(error);
        })
    }
    //done
    getStartedCustom() {
        this.subStage = 1;
        this.stage = null;
        this.startButtonClicked = 'getStartedCustom';
    }
    //done
    handleStartDateChange(event) {
        this.startDate = event.target.value;
    } 
    //done
    handleEndDateChange(event) {
        this.endDate = event.target.value;
    } 
    //done
    handleDateRange() {
        console.log('Start Date');
        console.log(this.startDate);
        console.log('End Date');
        console.log(this.endDate);

        if(this.startDate > this.endDate){
            this.dateRangeError = true;

        } else {

            
            getStartedCustomDates({ startDate: this.startDate, endDate: this.endDate })
            .then(result => {

                if(result) {

                    // Make Account & Order URLs for Custom Date Orders
                    let tempList = [];
                    result.forEach( ( record ) => {
                        let temp = Object.assign( {}, record );  

                        if ( temp.AccountId ) {

                            temp.AccountName = temp.Account.Name;
                            temp.AccountURL = "/" + temp.AccountId;
                        }
                        if ( temp.OrderNumber ) {

                            temp.OrderNumber = temp.OrderNumber;
                            temp.OrderURL = "/" + temp.Id;
                        }
                        
                        tempList.push( temp );
                        
                    });
                    this.ordersCustomDates = tempList;

                    this.subStage = 2;
                    this.dateRangeError = false;
                }
            })
            .catch(error => {
                console.error(error);
            })
        }

    }
    //done
    sortOrdersThisWeekIntoTables(resultOrdersThisWeek){
        // Make Account & Order URLs for This week Orders
        let tempThisWeek = [];
        resultOrdersThisWeek.forEach( ( record ) => {
            let temp = Object.assign( {}, record );  

            if ( temp.AccountId ) {

                temp.AccountName = temp.Account.Name;
                temp.AccountURL = "/" + temp.AccountId;
            }
            if ( temp.OrderNumber ) {

                temp.OrderNumber = temp.OrderNumber;
                temp.OrderURL = "/" + temp.Id;
            }
            
            tempThisWeek.push( temp );
            
        });
        this.ordersThisWeek = tempThisWeek;
    }
    //done
    sortOrdersLastWeekIntoTables(resultOrdersLastWeek){
        // Make Account URLs for Last Week Orders
        let tempLastWeek = [];
        resultOrdersLastWeek.forEach( ( record ) => {
            let temp = Object.assign( {}, record );  

            if ( temp.AccountId ) {

                temp.AccountName = temp.Account.Name;
                temp.AccountURL = "/" + temp.AccountId;
            }
            if ( temp.OrderNumber ) {

                temp.OrderNumber = temp.OrderNumber;
                temp.OrderURL = "/" + temp.Id;
            }
            
            tempLastWeek.push( temp );
            
        });
        this.ordersLastWeek = tempLastWeek;
    }
    //done
    sortOrdersNext5WeeksIntoTables(resultOrdersNext5Weeks){
        let tempNext5Weeks = [];
        const dateWeek1 = new Date();
        dateWeek1.setDate(dateWeek1.getDate() + (((1 + 7 - dateWeek1.getDay()) % 7) || 7) - 1);

        const dateWeek2 = new Date();
        dateWeek2.setDate(dateWeek2.getDate() + (((1 + 7 - dateWeek2.getDay()) % 7) || 7) + 6);

        const dateWeek3 = new Date();
        dateWeek3.setDate(dateWeek3.getDate() + (((1 + 7 - dateWeek3.getDay()) % 7) || 7) + 13);

        const dateWeek4 = new Date();
        dateWeek4.setDate(dateWeek4.getDate() + (((1 + 7 - dateWeek4.getDay()) % 7) || 7) + 20);

        const dateWeek5 = new Date();
        dateWeek5.setDate(dateWeek5.getDate() + (((1 + 7 - dateWeek5.getDay()) % 7) || 7) + 27);

        this.orders1WeekAway = [];
        this.orders2WeeksAway = [];
        this.orders3WeeksAway = [];
        this.orders4WeeksAway = [];
        this.orders5WeeksAway = [];

        resultOrdersNext5Weeks.forEach( ( record ) => {
            // Make Account & Order URLs for Next 5 Weeks Orders
            let temp = Object.assign( {}, record );  

            if ( temp.AccountId ) {

                temp.AccountName = temp.Account.Name;
                temp.AccountURL = "/" + temp.AccountId;
            }
            if ( temp.OrderNumber ) {

                temp.OrderNumber = temp.OrderNumber;
                temp.OrderURL = "/" + temp.Id;
            }

            let tempShipPickUpDate = new Date(temp.Ship_or_Pick_Up_Date__c);

            if(tempShipPickUpDate >= dateWeek1 && tempShipPickUpDate < dateWeek2){
                console.log('temp');
                console.log(temp);
                this.orders1WeekAway.push(temp);
                
            }
            else if(tempShipPickUpDate >= dateWeek2 && tempShipPickUpDate < dateWeek3){
                this.orders2WeeksAway.push(temp);
            }
            else if(tempShipPickUpDate >= dateWeek3 && tempShipPickUpDate < dateWeek4){
                this.orders3WeeksAway.push(temp);
            }
            else if(tempShipPickUpDate >= dateWeek4 && tempShipPickUpDate < dateWeek5){
                this.orders4WeeksAway.push(temp);
            }
            else {
                this.orders5WeeksAway.push(temp);
            }

            tempNext5Weeks.push(temp);

        });
        this.ordersNext5Weeks = tempNext5Weeks;
        console.log('this.orders1WeekAway');
        console.log(this.orders1WeekAway);
    }
    //done
    removeSelections() {
        this.ordersNext5Weeks = [];

        this.selectionIdsThisWeek.forEach( ( orderId ) => {
            let removeIndex0 = this.ordersThisWeek.findIndex( item => item.Id === orderId );
            if (removeIndex0 > -1) {
                this.ordersThisWeek.splice( removeIndex0, 1 );
            }
        });
        this.ordersThisWeek = [...this.ordersThisWeek];
        
        this.selectionIds1WeekAway.forEach( ( orderId ) => {
            let removeIndex1 = this.orders1WeekAway.findIndex( item => item.Id === orderId );
            console.log(removeIndex1);
            if (removeIndex1 > -1) {
                this.orders1WeekAway.splice( removeIndex1, 1 );
            }
        });
        this.orders1WeekAway = [...this.orders1WeekAway];

        this.selectionIds2WeeksAway.forEach( ( orderId ) => {
            let removeIndex2 = this.orders2WeeksAway.findIndex( item => item.Id === orderId );
            if (removeIndex2 > -1) {
                this.orders2WeeksAway.splice( removeIndex2, 1 );
            }
        });
        this.orders2WeeksAway = [...this.orders2WeeksAway];

        this.selectionIds3WeeksAway.forEach( ( orderId ) => {
            let removeIndex3 = this.orders3WeeksAway.findIndex( item => item.Id === orderId );
            if (removeIndex3 > -1) {
                this.orders3WeeksAway.splice( removeIndex3, 1 );
            }
        });
        this.orders3WeeksAway = [...this.orders3WeeksAway];

        this.selectionIds4WeeksAway.forEach( ( orderId ) => {
            let removeIndex4 = this.orders4WeeksAway.findIndex( item => item.Id === orderId );
            if (removeIndex4 > -1) {
                this.orders4WeeksAway.splice( removeIndex4, 1 );
            }
        });
        this.orders4WeeksAway = [...this.orders4WeeksAway];

        this.selectionIds5WeeksAway.forEach( ( orderId ) => {
            let removeIndex5 = this.orders5WeeksAway.findIndex( item => item.Id === orderId );
            if (removeIndex5 > -1) {
                this.orders5WeeksAway.splice( removeIndex5, 1 );
            }
        });
        this.orders5WeeksAway = [...this.orders5WeeksAway];

        this.selectionIdsLastWeek.forEach( ( orderId ) => {
            let removeIndex6 = this.ordersLastWeek.findIndex( item => item.Id === orderId );
            if (removeIndex6 > -1) {
                this.ordersLastWeek.splice( removeIndex6, 1 );
            }
        });
        this.ordersLastWeek = [...this.ordersLastWeek];

        this.selectionIdsCustomDates.forEach( ( orderId ) => {
            let removeIndex1 = this.ordersCustomDates.findIndex( item => item.Id === orderId );
            console.log(removeIndex1);
            if (removeIndex1 > -1) {
                this.ordersCustomDates.splice( removeIndex1, 1 );
            }
        });
        this.ordersCustomDates = [...this.ordersCustomDates];

        this.ordersNext5Weeks = [...this.ordersThisWeek, ...this.orders1WeekAway, ...this.orders2WeeksAway, ...this.orders3WeeksAway, ...this.orders4WeeksAway, ...this.orders5WeeksAway];

    }
    //done
    removeNotSelections() {
        this.ordersNext5Weeks = [];

        for(let i = 0; i < this.ordersThisWeek.length; i++ ) {
            let order = this.ordersThisWeek[i];
            let removeIndex0 = this.selectionIdsThisWeek.findIndex( selectionId => selectionId === order.Id );
            if (removeIndex0 == -1) {
                this.ordersThisWeek.splice( i, 1 );
                i--;
            }
        };
        this.selectionOrdersThisWeek = [];
        this.selectionIdsThisWeek = [];
        this.ordersThisWeek = [...this.ordersThisWeek];

        for(let i = 0; i < this.orders1WeekAway.length; i++ ) {
            let order = this.orders1WeekAway[i];
            let removeIndex0 = this.selectionIds1WeekAway.findIndex( selectionId => selectionId === order.Id );
            if (removeIndex0 == -1) {
                this.orders1WeekAway.splice( i, 1 );
                i--;
            }
        };
        this.selectionOrders1WeekAway = [];
        this.selectionIds1WeekAway = [];
        this.orders1WeekAway = [...this.orders1WeekAway];

        for(let i = 0; i < this.orders2WeeksAway.length; i++ ) {
            let order = this.orders2WeeksAway[i];
            let removeIndex0 = this.selectionIds2WeeksAway.findIndex( selectionId => selectionId === order.Id );
            if (removeIndex0 == -1) {
                this.orders2WeeksAway.splice( i, 1 );
                i--;
            }
        };
        this.selectionOrders2WeeksAway = [];
        this.selectionIds2WeeksAway = [];
        this.orders2WeeksAway = [...this.orders2WeeksAway];

        for(let i = 0; i < this.orders3WeeksAway.length; i++ ) {
            let order = this.orders3WeeksAway[i];
            let removeIndex0 = this.selectionIds3WeeksAway.findIndex( selectionId => selectionId === order.Id );
            if (removeIndex0 == -1) {
                this.orders3WeeksAway.splice( i, 1 );
                i--;
            }
        };
        this.selectionOrders3WeeksAway = [];
        this.selectionIds3WeeksAway = [];
        this.orders3WeeksAway = [...this.orders3WeeksAway];

        for(let i = 0; i < this.orders4WeeksAway.length; i++ ) {
            let order = this.orders4WeeksAway[i];
            let removeIndex0 = this.selectionIds4WeeksAway.findIndex( selectionId => selectionId === order.Id );
            if (removeIndex0 == -1) {
                this.orders4WeeksAway.splice( i, 1 );
                i--;
            }
        };
        this.selectionOrders4WeeksAway = [];
        this.selectionIds4WeeksAway = [];
        this.orders4WeeksAway = [...this.orders4WeeksAway];

        for(let i = 0; i < this.orders5WeeksAway.length; i++ ) {
            let order = this.orders5WeeksAway[i];
            let removeIndex0 = this.selectionIds5WeeksAway.findIndex( selectionId => selectionId === order.Id );
            if (removeIndex0 == -1) {
                this.orders5WeeksAway.splice( i, 1 );
                i--;
            }
        };
        this.selectionOrders5WeeksAway = [];
        this.selectionIds5WeeksAway = [];
        this.orders5WeeksAway = [...this.orders5WeeksAway];

        for(let i = 0; i < this.ordersLastWeek.length; i++ ) {
            let order = this.ordersLastWeek[i];
            let removeIndex0 = this.selectionIdsLastWeek.findIndex( selectionId => selectionId === order.Id );
            if (removeIndex0 == -1) {
                this.ordersLastWeek.splice( i, 1 );
                i--;
            }
        };
        this.selectionOrdersLastWeek = [];
        this.selectionIdsLastWeek = [];
        this.ordersLastWeek = [...this.ordersLastWeek];

        console.log('this.ordersCustomDates');
        console.log(this.ordersCustomDates);
        console.log('this.selectionIdsCustomDates');
        console.log(this.selectionIdsCustomDates);

        for(let i = 0; i < this.ordersCustomDates.length; i++ ) {
            let order = this.ordersCustomDates[i];
            let removeIndex0 = this.selectionIdsCustomDates.findIndex( selectionId => selectionId === order.Id );
            if (removeIndex0 == -1) {
                this.ordersCustomDates.splice( i, 1 );
                i--;
            }
        };
        this.selectionOrdersCustomDates = [];
        this.selectionIdsCustomDates = [];
        this.ordersCustomDates = [...this.ordersCustomDates];

        this.ordersNext5Weeks = [...this.ordersThisWeek, ...this.orders1WeekAway, ...this.orders2WeeksAway, ...this.orders3WeeksAway, ...this.orders4WeeksAway, ...this.orders5WeeksAway];

    }
    // done
    groupSelectedOrders() {  
        this.ordersNext5Weeks = [];  
        
        let truckGroup;
        this.selectionOrdersThisWeek.forEach( ( ord ) => {
            if(!truckGroup){ 
                truckGroup = ord.Truck_Group__c;
            }   
            else if(truckGroup) { 
                ord.Truck_Group__c = truckGroup;
            }

        });
        this.selectionOrdersThisWeek = [];
        this.selectionIdsThisWeek = [];
        this.ordersThisWeek = [...this.ordersThisWeek];

        truckGroup = null;
        this.selectionOrders1WeekAway.forEach( ( ord ) => {
            if(!truckGroup){ 
                truckGroup = ord.Truck_Group__c;
            }   
            else if(truckGroup) { 
                ord.Truck_Group__c = truckGroup;
            }

        });
        this.selectionOrders1WeekAway = [];
        this.selectionIds1WeekAway = [];
        this.orders1WeekAway = [...this.orders1WeekAway];

        truckGroup = null;
        this.selectionOrders2WeeksAway.forEach( ( ord ) => {
            if(!truckGroup){ 
                truckGroup = ord.Truck_Group__c;
            }   
            else if(truckGroup) { 
                ord.Truck_Group__c = truckGroup;
            }

        });
        this.selectionOrders2WeeksAway = [];
        this.selectionIds2WeeksAway = [];
        this.orders2WeeksAway = [...this.orders2WeeksAway];

        truckGroup = null;
        this.selectionOrders3WeeksAway.forEach( ( ord ) => {
            if(!truckGroup){ 
                truckGroup = ord.Truck_Group__c;
            }   
            else if(truckGroup) { 
                ord.Truck_Group__c = truckGroup;
            }

        });
        this.selectionOrders3WeeksAway = [];
        this.selectionIds3WeeksAway = [];
        this.orders3WeeksAway = [...this.orders3WeeksAway];

        truckGroup = null;
        this.selectionOrders4WeeksAway.forEach( ( ord ) => {
            if(!truckGroup){ 
                truckGroup = ord.Truck_Group__c;
            }   
            else if(truckGroup) { 
                ord.Truck_Group__c = truckGroup;
            }

        });
        this.selectionOrders4WeeksAway = [];
        this.selectionIds4WeeksAway = [];
        this.orders4WeeksAway = [...this.orders4WeeksAway];

        truckGroup = null;
        this.selectionOrders5WeeksAway.forEach( ( ord ) => {
            if(!truckGroup){ 
                truckGroup = ord.Truck_Group__c;
            }   
            else if(truckGroup) { 
                ord.Truck_Group__c = truckGroup;
            }

        });
        this.selectionOrders5WeeksAway = [];
        this.selectionIds5WeeksAway = [];
        this.orders5WeeksAway = [...this.orders5WeeksAway];

        truckGroup = null;
        this.selectionOrdersLastWeek.forEach( ( ord ) => {
            if(!truckGroup){ 
                truckGroup = ord.Truck_Group__c;
            }   
            else if(truckGroup) { 
                ord.Truck_Group__c = truckGroup;
            }

        });
        this.selectionOrdersLastWeek = [];
        this.selectionIdsLastWeek = [];
        this.ordersLastWeek = [...this.ordersLastWeek];
        
        truckGroup = null;
        this.selectionOrdersCustomDates.forEach( ( ord ) => {
            if(!truckGroup){ 
                truckGroup = ord.Truck_Group__c;
            }   
            else if(truckGroup) { 
                ord.Truck_Group__c = truckGroup;
            }

        });
        this.selectionOrdersCustomDates = [];
        this.selectionIds1CustomDates = [];
        this.ordersCustomDates = [...this.ordersCustomDates];

        this.ordersNext5Weeks = [...this.ordersThisWeek, ...this.orders1WeekAway, ...this.orders2WeeksAway, ...this.orders3WeeksAway, ...this.orders4WeeksAway, ...this.orders5WeeksAway];
    
    }
    //done
    ungroupOrdersThisWeek() {
        let truckGroup = 1;
        this.ordersNext5Weeks = [];

        if(this.startButtonClicked = 'getStarted'){

            this.ordersThisWeek.forEach( ( ord ) => {
                ord.Truck_Group__c = truckGroup;
                truckGroup = truckGroup + 1;
            });
            this.ordersThisWeek = [...this.ordersThisWeek];

            this.orders1WeekAway.forEach( ( ord ) => {
                ord.Truck_Group__c = truckGroup;
                truckGroup = truckGroup + 1;
            });
            this.orders1WeekAway = [...this.orders1WeekAway];

            this.orders2WeeksAway.forEach( ( ord ) => {
                ord.Truck_Group__c = truckGroup;
                truckGroup = truckGroup + 1;
            });
            this.orders2WeeksAway = [...this.orders2WeeksAway];

            this.orders3WeeksAway.forEach( ( ord ) => {
                ord.Truck_Group__c = truckGroup;
                truckGroup = truckGroup + 1;
            });
            this.orders3WeeksAway = [...this.orders3WeeksAway];

            this.orders4WeeksAway.forEach( ( ord ) => {
                ord.Truck_Group__c = truckGroup;
                truckGroup = truckGroup + 1;
            });
            this.orders4WeeksAway = [...this.orders4WeeksAway];

            this.orders5WeeksAway.forEach( ( ord ) => {
                ord.Truck_Group__c = truckGroup;
                truckGroup = truckGroup + 1;
            });
            this.orders5WeeksAway = [...this.orders5WeeksAway];
        }
        if(this.startButtonClicked = 'getStartedLastWeek'){

            truckGroup = 1;
            this.ordersThisWeek.forEach( ( ord ) => {
                ord.Truck_Group__c = truckGroup;
                truckGroup = truckGroup + 1;
            });
            this.ordersThisWeek = [...this.ordersThisWeek];

            this.ordersLastWeek.forEach( ( ord ) => {
                ord.Truck_Group__c = truckGroup;
                truckGroup = truckGroup + 1;
            });
            this.ordersLastWeek = [...this.ordersLastWeek];
        }
        if(this.startButtonClicked = 'getStartedCustomDates'){

            truckGroup = 1;
            this.ordersCustomDates.forEach( ( ord ) => {
                ord.Truck_Group__c = truckGroup;
                truckGroup = truckGroup + 1;
            });
            this.ordersCustomDates = [...this.ordersCustomDates];

        }
        this.ordersNext5Weeks = [...this.ordersThisWeek, ...this.orders1WeekAway, ...this.orders2WeeksAway, ...this.orders3WeeksAway, ...this.orders4WeeksAway, ...this.orders5WeeksAway];
    }
    // done
    acceptGroupings() {
        this.isLoading = true;  
        let ordersList = [];
        if(this.startButtonClicked = 'getStarted'){
            ordersList = this.ordersThisWeek;
        }
        if(this.startButtonClicked = 'getStartedLastWeek'){
            ordersList = this.ordersLastWeek;
        } 
        if(this.startButtonClicked = 'getStartedCustom'){
            ordersList = this.ordersCustomDates;
        } 
        

        acceptGroupings({ ordersNext5Weeks: this.ordersNext5Weeks})
        .then(result => {

            if(result) {

                if(result.error){

                    window.alert(result.message);

                } else {

                    getShipmentFieldSet()
                    .then((result) => {

                        if(result) {
                            console.log(result);
                            this.shipmentFields = result;
                        }
                    })
                    .catch(error => {
                        console.error(error);
                    })

                    this.truckOrderMappingThis = result.truckOrderMappingThis;
                    this.isSuccess = result.isSuccess;
                    this.delOLI = result.delOLI;
                    this.insertTasks = result.insertTasks;
                    this.insertFreights = result.insertFreights;
                    this.insertShipments = result.insertShipments;
                    
                    this.position = 0;
                    this.updateShipment = this.insertShipments[0];
                    this.displayRelatedOrders = this.truckOrderMappingThis[this.updateShipment.Truck_Group__c];

                    if(this.displayRelatedOrders){
                        // Make Account & Order URLs for displayRelatedOrders
                        let tempList = [];
                        this.displayRelatedOrders.forEach( ( record ) => {
                            let temp = Object.assign( {}, record );  
            
                            if ( temp.AccountId ) {
            
                                temp.AccountName = temp.Account.Name;
                                temp.AccountURL = "/" + temp.AccountId;
                            }
                            if ( temp.OrderNumber ) {
            
                                temp.OrderNumber = temp.OrderNumber;
                                temp.OrderURL = "/" + temp.Id;
                            }
                            
                            tempList.push( temp );
                            
                        });
                        this.displayRelatedOrders = tempList;
                    }

                    this.stage = 3;
                    this.isLoading = false;
                    this.subStage = null;
                    }

            }
        })
        .catch(error => {
            console.error(error);
        })
    }
    // done
    cancel(){
        this.stage = 0;
        this.ordersLastWeek = null;
        this.ordersThisWeek = null;
        this.ordersNext5Weeks = null;
        this.ordersCustomDates = null;
        this.subStage = null;
        this.dateRangeError = false;

        cancelShipments({ insertShipments : this.insertShipments})
            .then((result) => {
            
                if(result) {
                    console.log('deleted shipments');
                }
            })
            .catch(error => {
                console.error(error);
            })
        
        cancelFreights({ insertFreights : this.insertFreights})
            .then((result) => {
            
                if(result) {
                    console.log('deleted freights');
                }
            })
            .catch(error => {
                console.error(error);
            })
        
    }
    // done
    done(){
        this.stage = 0;
        this.ordersLastWeek = null;
        this.ordersThisWeek = null;
        this.ordersNext5Weeks = null;
        
    }
    // done
    nextTruck(event) {

        this.position ++;
          
        if(this.insertShipments.length > this.position){

            this.updateShipment = this.insertShipments[this.position];
            this.displayRelatedOrders = this.truckOrderMappingThis[this.updateShipment.Truck_Group__c];

            if(this.displayRelatedOrders){
                // Make Account & Order URLs for displayRelatedOrders
                let tempList = [];
                this.displayRelatedOrders.forEach( ( record ) => {
                    let temp = Object.assign( {}, record );  
    
                    if ( temp.AccountId ) {
    
                        temp.AccountName = temp.Account.Name;
                        temp.AccountURL = "/" + temp.AccountId;
                    }
                    if ( temp.OrderNumber ) {
    
                        temp.OrderNumber = temp.OrderNumber;
                        temp.OrderURL = "/" + temp.Id;
                    }
                    
                    tempList.push( temp );
                    
                });
                this.displayRelatedOrders = tempList;
            }
        }
        else {

            let ordersList = [];
            if(this.startButtonClicked = 'getStarted'){
                ordersList = this.ordersThisWeek;
            }
            if(this.startButtonClicked = 'getStartedLastWeek'){
                ordersList = this.ordersLastWeek;
            } 
            if(this.startButtonClicked = 'getStartedCustom'){
                ordersList = this.ordersCustomDates;
            } 


            afterLastTruck({updateShipments: this.insertShipments, truckOrderMappingThis: this.truckOrderMappingThis, allOrders: ordersList, insertFreights: this.insertFreights, insertTasks: this.insertTasks, delOLI: this.delOLI})

                .then((result) => {

                    if(result) {

                        let tempList = [];
                        result.forEach( ( record ) => {
                            let temp = Object.assign( {}, record );  
            
                            if ( temp.Name ) {
            
                                temp.Name = temp.Name;
                                temp.shipmentURL = "/" + temp.Id;
                            }
                            
                            tempList.push( temp );
                            
                        });
                        this.completedShipment = tempList;

                    }
                })
                .catch(error => {
                    console.error(error);
                })
            
            this.stage = 4;
        }
    }
    // done
    addSelectionOrdersThisWeek(event){
        this.selectionOrdersThisWeek = event.detail.selectedRows;
        this.selectionIdsThisWeek = [];
        this.selectionOrdersThisWeek.forEach( ( ord ) => {
            this.selectionIdsThisWeek.push(ord.Id);
        });
    }
    // done
    addSelectionOrders1WeekAway(event){
        this.selectionOrders1WeekAway = event.detail.selectedRows;
        this.selectionIds1WeekAway = [];
        this.selectionOrders1WeekAway.forEach( ( ord ) => {
            this.selectionIds1WeekAway.push(ord.Id);
        });
    }
    // done
    addSelectionOrders2WeeksAway(event){
        this.selectionOrders2WeeksAway = event.detail.selectedRows;
        this.selectionIds2WeeksAway = [];
        this.selectionOrders2WeeksAway.forEach( ( ord ) => {
            this.selectionIds2WeeksAway.push(ord.Id);
        });
    }
    // done
    addSelectionOrders3WeeksAway(event){
        this.selectionOrders3WeeksAway = event.detail.selectedRows;
        this.selectionIds3WeeksAway = [];
        this.selectionOrders3WeeksAway.forEach( ( ord ) => {
            this.selectionIds3WeeksAway.push(ord.Id);
        });
    }
    // done
    addSelectionOrders4WeeksAway(event){
        this.selectionOrders4WeeksAway = event.detail.selectedRows;
        this.selectionIds4WeeksAway = [];
        this.selectionOrders4WeeksAway.forEach( ( ord ) => {
            this.selectionIds4WeeksAway.push(ord.Id);
        });
    }
    // done
    addSelectionOrders5WeeksAway(event){
        this.selectionOrders5WeeksAway = event.detail.selectedRows;
        this.selectionIds5WeeksAway = [];
        this.selectionOrders5WeeksAway.forEach( ( ord ) => {
            this.selectionIds5WeeksAway.push(ord.Id);
        });
    }
    // done
    addSelectionOrdersLastWeek(event){
        this.selectionOrdersLastWeek = event.detail.selectedRows;
        this.selectionIdsLastWeek = [];
        this.selectionOrdersLastWeek.forEach( ( ord ) => {
            this.selectionIdsLastWeek.push(ord.Id);
        });
    }
    // done
    addSelectionOrdersCustomDates(event){
        this.selectionOrdersCustomDates = event.detail.selectedRows;
        this.selectionIdsCustomDates = [];
        this.selectionOrdersCustomDates.forEach( ( ord ) => {
            this.selectionIdsCustomDates.push(ord.Id);
        });
    }

    get shipmentColumns() {
        return [{label: "RFQ", fieldName: "shipmentURL", type: "url", typeAttributes: { label: { fieldName: "Name" }, target: "_blank"}}];
    }

    get isStage0() {
        return this.stage == 0;
    }

    get isStage1() {
        return this.stage == 1;
    }

    get isStage2() {
        return this.stage == 2;
    }

    get isStage1or2() {
        return (this.stage == 1 || this.stage == 2);
    }

    get isStage1or2orSubStage2() {
        return (this.stage == 1 || this.stage == 2 || this.subStage == 2);
    }

    get isStage3() {
        return this.stage == 3;
    }

    get isStage4() {
        return this.stage == 4;
    }

    get isSubStage1() {
        return this.subStage == 1;
    }

    get isSubStage2() {
        return this.subStage == 2;
    }

    get isDateRangeError() {
        return this.dateRangeError;
    }

    get hasOrdersForWeek1() {
        return this.orders1WeekAway && this.orders1WeekAway.length > 0;
    }

    get hasOrdersForWeek2() {
        return this.orders2WeeksAway && this.orders2WeeksAway.length > 0;
    }

    get hasOrdersForWeek3() {
        return this.orders3WeeksAway && this.orders3WeeksAway.length > 0;
    }

    get hasOrdersForWeek4() {
        return this.orders4WeeksAway && this.orders4WeeksAway.length > 0;
    }

    get hasOrdersForWeek5() {
        return this.orders5WeeksAway && this.orders5WeeksAway.length > 0;
    }

}