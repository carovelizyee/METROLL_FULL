import { LightningElement,track, api} from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getRelatedOrderLineItems from '@salesforce/apex/OperatorsWorkOrderDetails.getRelatedOrderLineItemsByWOId';//OLIS
import getRelatedUsageItems from '@salesforce/apex/OperatorsWorkOrderDetails.getRelatedUsageItemsByWOId'; //coils
import getPicklistValues from '@salesforce/apex/OperatorsWorkOrderDetails.getPicklistValues';
import getWOInfo from '@salesforce/apex/OperatorsWorkOrderDetails.getWOInfo';
import saveWorkOrderDetails from '@salesforce/apex/OperatorsWorkOrderDetails.saveWorkOrderDetails';
import saveCoilUsageLinearFeet from '@salesforce/apex/OperatorsWorkOrderDetails.saveCoilUsageLinearFeet';
import saveCoilScrapAndMemo from '@salesforce/apex/OperatorsWorkOrderDetails.saveCoilUsageScrapAndMemo';
import updatePreSchedule from '@salesforce/apex/OperatorsWorkOrderDetails.updatePreSchedule';
import uploadFile from '@salesforce/apex/FileUploaderController.uploadFile'

export default class BundleCompletedModal extends NavigationMixin(LightningElement) {

    @api recordId;
    lineItemsArray = [];//olis
    lineItemsSelected =0;
    CoilUsageArray = [];//coils
    coilsUsageSelected = 0;
    locationValues = [];
    locationValue;
    coilUsageId = '';
    working = false;
    twoStepProcess = false;
    onStepTwo = false;
    woInformation;
    packInstructions = '';
    @track bundleLabel='';
    @track TrimWOCompleted = false;
    TrimWO = false;

    @track currentCoil=null;

    @track submit = false;
    @track results;
    @track numberOfOLIs = 0;
    @track trackingtoken;
    disableFinish=true;
    disableCancel=false;
    fileUploading=false;
    @track fileData = [];
    /*@track filenames = [];*/
    employeeList= [];
    selectedEmployee;
    bundleId='';


    
    // Track the steps
    step0 = true;
    step1 = false;
    step2 = false;
    step3 = false;
    step4 = false;
    step5 = false;
    step6 = false;
    step7 = false;
    showNextCoil = false;

    connectedCallback() {
        console.log('connectedCallback');
        this.setCoilId();
        this.getWoInformation();
        this.getRelatedOrderLineItems() //olis
        this.getRelatedUsageItems(); //coils
        this.getLocationValues();
        this.trackingtoken = this.rand();
        console.log(this.trackingtoken);

    }
    showToast(theTitle, theMsg, theVariant) {
        /*console.log(showToast);
        this.dispatchEvent(new ShowToastEvent({title: theTitle, message: theMsg, variant: theVariant}));*/
        window.alert(theMsg);
    }
    showToastError(theTitle, theMsg) {
        this.showToast(theTitle, theMsg, 'error');
    }
    showToastWarning(theTitle, theMsg) {
        this.showToast(theTitle, theMsg, 'warning');
    }

    showToastSuccess(theTitle, theMsg) {
        this.showToast(theTitle, theMsg, 'success');
    }

    @track isModalOpen = true;
    @track isSecondModalOpen = false;

    openModal() {
        this.isModalOpen = true;
    }

    closeModal() {
        if(this.step0 || this.step1 ){
            this.isModalOpen = false;
        }
        else if(this.step7 == false) {
            this.showToastError('','Please finish the whole process');
        }
        else {
            console.log('close modal-afterstep7');
            console.log(this.disableFinish);
            if (this.disableFinish == true) {
                this.showToastError('', 'Please upload at least one file');
            } else {
                this.isModalOpen = false;
            }
        }
    }

    stepOneOnly() {
        console.log('stepOneOnly');
        console.log(this.recordId);
        updatePreSchedule({ woId: this.recordId })
            .then(result => {
                console.log(result);
                if(result) {
                    if (result.success) {
                        this.showToast('','First step completed sucessfully');
                        this.isModalOpen = false;
                    } else {
                        this.showToastError('Error', result.error );
                    }
                }

            })
            .catch(error => {
                this.working = false;
                this.showToastError('Get Help', error );
            })


    }

    afterStep7() {
        this.working = true;
        console.log('close modal-afterstep7');
        console.log(this.trackingtoken);
        if(this.disableFinish == true){
            this.showToastError('','Please upload at least one file');
        }
        else{
            this.closeModal();
        }
        this.working = false;

        /*filesUploaded({trackingToken: this.trackingtoken })
            .then( result=>{
                console.log('files has been uploaded');
                console.log(result);
                this.working = false;
                if(result) {
                    this.isModalOpen = false;
                }
                else{
                    this.isModalOpen = false;
                    //this.showToastError('', 'Please upload the Bundle\'s pictures');
                }
            }).catch(error => {
                this.working = false;
                console.log('exception');
                console.log(error);
                this.showToastError('Get Help', error);
        });*/

    }

    confirmPackaging() {
        console.log('confirmPackaging');
        this.step1 = false;
        if(this.woInformation.isNonManufactured == true || this.woInformation.isOutsourced == true) {
            this.currentCoil = {coilName:'none'};
            this.currentCoil.olis=[];
            console.log(this.currentCoil);
            this.step2 = false;
            this.step3 = true;
        }
        else if(this.CoilUsageArray.length>0) {
            this.step2 = true;
        }
        else{
            this.showToast('','All coils are completely used');
            this.step2 = false;
            this.step5 = true;
        }
    }

    nextStep() {
        console.log('nextStep');
        console.log(this.selectedEmployee);
        if (this.selectedEmployee == undefined || this.selectedEmployee == '') {
            this.showToast('', 'Please select your employee name');
        } else {
            this.step0 = false;
            if (this.packInstructions == '' || this.packInstructions == undefined) {
                this.step1 = false;
                if (this.woInformation.isNonManufactured == true || this.woInformation.isOutsourced == true) {
                    this.currentCoil = {coilName: 'none'};
                    this.currentCoil.olis = [];
                    this.step2 = false;
                    this.step3 = true;
                } else if (this.CoilUsageArray.length > 0) {
                    this.step2 = true;
                } else {
                    this.showToast('', 'All coils are completely used');
                    this.step2 = false;
                    this.step5 = true;
                }
            } else {
                this.step1 = true;
            }
        }
    }

    nextCoil(){
        console.log('nextcoil');
        console.log(this.currentCoil);
        console.log(this.CoilUsageArray);
        let errorMsg='';
        let olispiecesMade = this.collectOLIsPiecesMade();
        this.resetOLIsPiecesMade();

        console.log('olispiecesMade');
        console.log(olispiecesMade);

        for (let i = 0; i < olispiecesMade.length; i++) {
            if (olispiecesMade[i].manufactured) {
                if (olispiecesMade[i].show == true && (olispiecesMade[i].quantityMade == "" || olispiecesMade[i].quantityMade == 0)) {
                    //errorMsg = '"Pieces made" cannot be zero. Please enter a value';
                    olispiecesMade[i].quantityMade = 0;
                } else if (olispiecesMade[i].show && (olispiecesMade[i].quantityMade > olispiecesMade[i].quantityRemaining)) {
                    //errorMsg = '"Pieces made" cannot be greater than "Qty Remaining". Please enter a value below or equal to ' + olispiecesMade[i].quantityRemaining;
                } else if (olispiecesMade[i].quantityMade <= olispiecesMade[i].quantityRemaining) {
                    olispiecesMade[i].quantityRemaining = olispiecesMade[i].quantityRemaining - olispiecesMade[i].quantityMade;
                    olispiecesMade[i].show = olispiecesMade[i].manufactured && olispiecesMade[i].quantityRemaining > 0;
                }

                for (let j = 0; j < this.lineItemsArray.length; j++) {
                    if (this.lineItemsArray[j].id == olispiecesMade[i].id) {
                        this.lineItemsArray[j].show = olispiecesMade[i].show;
                        this.lineItemsArray[j].quantityRemaining = olispiecesMade[i].quantityRemaining;
                    }
                }
            }
        }


        console.log('olispiecesMade- after processing');
        console.log(olispiecesMade);
        console.log('this.CoilUsageArray');
        console.log(this.CoilUsageArray);
        console.log('this.currentCoil.position');
        console.log(this.currentCoil.position);

        console.log('this.woInformation');
        console.log(this.woInformation);
        //Assign the values captured by the user
        if(this.woInformation.isNonManufactured == false && this.woInformation.isOutsourced == false) {
            this.CoilUsageArray[this.currentCoil.position].olis = olispiecesMade;
        }
        console.log('1');
        this.currentCoil.olis = olispiecesMade;
        console.log('2');
        console.log('this.CoilUsageArray with olis');
        console.log(this.CoilUsageArray)

        console.log('current coils with olis');
        console.log(this.currentCoil);


        /*********************************/
        if(errorMsg != ''){
            this.showToastError('',errorMsg);
        }
        else {
            console.log('no errors');
            console.log(this.bundleId);
            this.working = true;
            var param = JSON.stringify(this.currentCoil);
            console.log('param');
            console.log(param);
            if (this.woInformation.isNonManufactured == false && this.woInformation.isOutsourced == false) {
                saveCoilUsageLinearFeet({coilUsageJson: param, woId: this.recordId, operator: this.selectedEmployee, bundleId: this.bundleId})
                    .then(result => {
                        console.log('success');
                        this.working = false;
                        console.log(result);
                        if (result) {
                            if (result.success) {
                                console.log('Coil linear feet saved sucesfully');
                                if(this.bundleId == '' && result.bundleId != '') {
                                    this.bundleId = result.bundleId;
                                }
                                console.log( this.bundleId);

                                if (this.currentCoil.position < this.CoilUsageArray.length) {
                                    let nextPosition = this.currentCoil.position + 1;
                                    this.currentCoil = null;
                                    for (let i = nextPosition; i < this.CoilUsageArray.length; i++) {
                                        console.log(i);
                                        console.log(this.CoilUsageArray[i].used);
                                        if (this.CoilUsageArray[i].used) {
                                            this.currentCoil = this.CoilUsageArray[i];
                                            break;
                                        }
                                    }
                                    console.log('this.currentCoil - new current coil');
                                    console.log(this.currentCoil);
                                    if (this.currentCoil == null) {
                                        this.step4 = false;
                                        this.step5 = true;
                                        this.showNextCoil = false;
                                    }
                                } else {
                                    this.step4 = false;
                                    this.step5 = true;
                                    this.showNextCoil = false;
                                }
                            }
                        } else {
                            this.working = false;
                            console.log('error');
                            console.log(result.error);
                            this.showToastError('Error', result.error);
                        }
                    })
                    .catch(error => {
                        this.working = false;

                        console.log('exception');
                        console.log(error);
                        this.showToastError('Get Help', error);
                    })

            } else {
                this.working = false;
                this.step4 = false;
                this.step5 = true;

                this.showNextCoil = false;
            }

        }
    }
    moreCoilUsage(){
        this.onStepTwo = false;
    }
    noMoreCoilUsage(){
        this.onStepTwo = false;
        this.step2 = false;
        if(this.lineItemsArray.length>0){
            this.step3 = true;
        }
        else{
            this.showToast('','There isn\'t any Order Line Items with pieces remaining' );
            this.step5 = true;
        }
    }

    coilsChosen(){
        console.log('coilschosen()');
        this.CoilUsageArray = this.collectCoilDataUsage();
        console.log( this.CoilUsageArray);
        let oneSelected = false;
        let callSaveMethod = false;
        let cancontinue = true;
        console.log(oneSelected);
        var errorMsg='';


        for (let i = 0; i < this.CoilUsageArray.length; i++) {
            console.log('current item');
            console.log(this.CoilUsageArray[i]);
            if( this.CoilUsageArray[i].gone && !this.CoilUsageArray[i].used ){
                if(errorMsg == '')
                    errorMsg = 'If Coil is marked as "Coil completely gone", please select the Coil as "Coil Used in This Bundle"';
            }
            if (this.CoilUsageArray[i].used) {
                this.CoilUsageArray[i].position = i;

                console.log(this.CoilUsageArray[i].LFscrap);
                console.log(this.CoilUsageArray[i].memo);
                if( (this.CoilUsageArray[i].LFscrap != '' && this.CoilUsageArray[i].LFscrap != undefined)
                    && (this.CoilUsageArray[i].memo == '' || this.CoilUsageArray[i].memo == undefined)){
                    if(errorMsg == '') {
                        errorMsg = 'Please enter "Memo re Usage" for the Coils with Scrap';
                    }
                }

                console.log('----');
                console.log(this.CoilUsageArray[i].coilIDConfirm);
                console.log(this.CoilUsageArray[i].coilName);




                if(this.CoilUsageArray[i].gone == true) {
                    if (this.CoilUsageArray[i].coilIDConfirm == '' ||
                        this.CoilUsageArray[i].coilIDConfirm == undefined ||
                        this.CoilUsageArray[i].coilIDConfirm.trim() != this.CoilUsageArray[i].coilName.trim()) {
                        console.log('---- 1');
                        if (this.CoilUsageArray[i].coilIDConfirm.trim() != this.CoilUsageArray[i].coilName.trim().substring(1)) {
                            if (errorMsg == '') {
                                errorMsg = 'If the coil is completely gone, please confirm the Coil ID for each one';
                            }
                        }
                    }
                }

                oneSelected =  this.CoilUsageArray[i].used || oneSelected;
                this.coilsUsageSelected++;
                if(this.currentCoil == null){
                    this.currentCoil =this.CoilUsageArray[i];
                }

                callSaveMethod =  this.CoilUsageArray[i].gone || callSaveMethod;
                callSaveMethod =  this.CoilUsageArray[i].LFscrap != '' || callSaveMethod;
                callSaveMethod =  this.CoilUsageArray[i].LFUsed != '' || callSaveMethod;
            }
        }

        console.log(oneSelected);
        console.log(oneSelected==false);
        console.log('callSaveMethod');
        console.log(callSaveMethod);
        console.log('erromsg');
        console.log(errorMsg);
        console.log('this.currentCoil before saving method');
        console.log(JSON.stringify(this.currentCoil));


        if(oneSelected==false){
            this.showToastWarning('','Please select at least one coil');
        }
        else if(errorMsg != ''){
            this.showToastError('',errorMsg);
        }
        else {
            console.log('no errors');
            if(callSaveMethod) {
                console.log('something to save');
                this.working = true;
                var param = JSON.stringify(this.CoilUsageArray);
                console.log(param);
                console.log(this.CoilUsageArray);
                saveCoilScrapAndMemo({coilUsageJson: param, operator: this.selectedEmployee, woId: this.recordId})
                    .then(result => {
                        console.log('success');
                        this.working = false;
                        console.log(result);
                        if (result) {
                            if (result.success) {
                                console.log('Coil Scrap and Memo saved sucessfully');
                                this.step2 = false;
                                console.log('this.bundleId');

                                this.bundleId = result.bundleId;
                                console.log(this.bundleId);


                                if(this.lineItemsArray.length>0){
                                    this.step3 = true;
                                }
                                else{
                                    this.showToast('','There isn\'t any Order Line Items with pieces remaining' );
                                    this.step5 = true;
                                }

                                /*window.open("/apex/LabelGeneratorBundle?id=" + result.bundleId);
                                if (result.redirect)
                                    window.location.href = window.location.origin + '/apex/ProductionSchedulePage';*/
                            } else {
                                this.working = false;
                                cancontinue= false;
                                console.log('error');
                                console.log(result.error);
                                this.showToastError('Error', result.error);
                            }
                        }

                    })
                    .catch(error => {
                        this.working = false;
                        cancontinue= false;
                        console.log('exception');
                        console.log(error);
                        this.showToastError('Get Help', error);
                    })
            }
            else{
                this.step2 = false;
                if(this.lineItemsArray.length>0){
                    this.step3 = true;
                }
                else{
                    this.showToast('','There isn\'t any Order Line Items with pieces remaining' );
                    this.step5 = true;
                }
            }
        }
    }

    OLIsChosen(){
        console.log('OLIsChosen');
        this.lineItemsArray= this.collectOLIsData();
        console.log(this.lineItemsArray);

        let oneSelected = false;
        for (let i = 0; i < this.lineItemsArray.length; i++) {
            this.lineItemsArray[i].show = this.lineItemsArray[i].manufactured;
            if (this.lineItemsArray[i].manufactured) {
                this.lineItemsArray[i].position = i;
                oneSelected =  this.lineItemsArray[i].manufactured || oneSelected;
                this.lineItemsSelected++;
            }
        }
        console.log('this.lineItemsArray after processing');
        console.log(this.lineItemsArray);
        console.log(oneSelected);
        if(oneSelected==false){
            this.showToastWarning('','Please select at least one order item');
        }
        else{
            console.log('aaa')
            this.step3 = false;
            this.step4 = true;
            this.showNextCoil = true;


            console.log(this.step3);
            console.log(this.step4);
            console.log(this.showNextCoil);
            console.log('this.currentCoil');
            console.log(JSON.stringify(this.currentCoil));
        }
    }

    /*saveCoilUsageLinearFeet( ) {
        this.working = true;
        saveCoilUsageLinearFeet({coilusage: this.currentCoil})
            .then(result => {
                this.working = false;
                if(result) {
                    if (result.success) {
                        this.showToastSuccess('', 'Coil saved sucessfully');
                        /!*window.open("/apex/LabelGeneratorBundle?id=" + result.bundleId);
                        if (result.redirect)
                            window.location.href = window.location.origin + '/apex/ProductionSchedulePage';*!/
                    } else {
                        this.showToastError('Error', result.error );
                    }
                }

            })
            .catch(error => {
                this.working = false;
                this.showToastError('Get Help', error );
            })
    }*/
    afterStep6(){

        this.step6=false;
        this.step7=true;
        this.disableCancel=true;
    }
    saveWorkOrderDetails(lstLinItems, uslinitems) {
        console.log('saveWorkOrderDetails');
        this.working = true;
        var param;
        if(this.woInformation.isNonManufactured == true || this.woInformation.isOutsourced == true){
            param = JSON.stringify(this.currentCoil);
        }
        else{
            param = JSON.stringify(this.CoilUsageArray);
        }
        console.log(param);
        saveWorkOrderDetails({coilUsageJson: param, location: this.locationValue, woId: this.recordId,
                                    isNonManufactured: this.woInformation.isNonManufactured, isOutsourced:this.woInformation.isOutsourced,
                                    trimCompletedWO: this.TrimWOCompleted,
                                    bundleId: this.bundleId})
        .then(result => {
            this.working = false;
            if(result) {
                if (result.success) {
                    this.bundleLabel = "/apex/LabelGeneratorBundle?id=" + result.bundleId;
                    this.bundleId = result.bundleId;
                    /*window.open("/apex/LabelGeneratorBundle?id=" + result.bundleId);*/
                    //https://metroll--prodplan--c.sandbox.vf.force.com/apex/LabelGeneratorBundle?id=a1p3J000001supj
                    this.step5 = false;
                    this.step6 = true;
                } else {
                    this.showToastError('Error', result.error );
                }
            }
            
        })
        .catch(error => {
            this.working = false;
            this.showToastError('Get Help', error );
        })
    }

    handleLocationChange(event) {
        this.locationValue = event.target.value;
    }

    handleTrimChange(event) {
        this.TrimWOCompleted = event.target.value;
    }

    handleGone(event) {
        console.log('handleGone');
        console.log(event.target.value);
        console.log(event.target.checked);
        let isGone = event.target.checked;

            console.log('is completely gone');
            let CoilUsageCopy = JSON.parse(JSON.stringify(this.CoilUsageArray));
            console.log(CoilUsageCopy);

            let coilGone = this.template.querySelectorAll('[data-name="gone"]');
            coilGone.forEach(qnty => {

                if(CoilUsageCopy && CoilUsageCopy.length) {
                    CoilUsageCopy.forEach(itemUse => {
                        if(itemUse.Useid === qnty.dataset.id) {
                            itemUse.gone = qnty.checked;

                        }
                    })
                }
            });
            console.log('after CoilUsageCopy');
            console.log(CoilUsageCopy);

            this.CoilUsageArray = CoilUsageCopy;

            console.log('this.CoilUsageArray');
            console.log(this.CoilUsageArray);
    }

    handleChangeEmployee(event) {
        console.log('handleChangeEmployee');
        this.selectedEmployee = event.target.value;
        console.log(this.selectedEmployee);
    }

    collectOLIsPiecesMade() {
        let lineItemsCopy = JSON.parse(JSON.stringify(this.lineItemsArray));

        let quantityValuse = this.template.querySelectorAll('[data-name="quantityMade"]');
        quantityValuse.forEach(qnty => {
            if(lineItemsCopy && lineItemsCopy.length) {
                lineItemsCopy.forEach(item => {
                    if(item.id === qnty.dataset.id) item.quantityMade = qnty.value;
                })
            }
        })

        return lineItemsCopy;
    }
    resetOLIsPiecesMade() {
        let lineItemsCopy = JSON.parse(JSON.stringify(this.lineItemsArray));

        let quantityValuse = this.template.querySelectorAll('[data-name="quantityMade"]');
        quantityValuse.forEach(qnty => {
            if(lineItemsCopy && lineItemsCopy.length) {
                lineItemsCopy.forEach(item => {
                    if(item.id === qnty.dataset.id)  qnty.value='';
                })
            }
        })

        return lineItemsCopy;
    }

    collectOLIsData() {
        let lineItemsCopy = JSON.parse(JSON.stringify(this.lineItemsArray));

        let quantityValuse = this.template.querySelectorAll('[data-name="quantity"]');
        quantityValuse.forEach(qnty => {
            if(lineItemsCopy && lineItemsCopy.length) {
                lineItemsCopy.forEach(item => {
                    if(item.id === qnty.dataset.id) item.quantity = qnty.value;
                })
            }
        })

        let manufactured = this.template.querySelectorAll('[data-name="manufactured"]');
        manufactured.forEach(qnty => {
            if(lineItemsCopy && lineItemsCopy.length) {
                lineItemsCopy.forEach(item => {
                    if(item.id === qnty.dataset.id) item.manufactured = qnty.checked;
                })
            }
        })

        return lineItemsCopy;
    }



    collectCoilDataUsage() {
        let CoilUsageCopy = JSON.parse(JSON.stringify(this.CoilUsageArray));

        let lfScrapquantity = this.template.querySelectorAll('[data-name="LFscrap"]');
        lfScrapquantity.forEach(qnty => {
            if(CoilUsageCopy && CoilUsageCopy.length) {
                CoilUsageCopy.forEach(itemUse => {
                    if(itemUse.Useid === qnty.dataset.id) itemUse.LFscrap = qnty.value;
                })
            }
        })
        let lfUsedquantity = this.template.querySelectorAll('[data-name="LFUsed"]');
        lfUsedquantity.forEach(qnty => {
            if(CoilUsageCopy && CoilUsageCopy.length) {
                CoilUsageCopy.forEach(itemUse => {
                    if(itemUse.Useid === qnty.dataset.id) itemUse.LFUsed = parseInt(qnty.value);
                })
            }
        })
        let memoNotes = this.template.querySelectorAll('[data-name="memo"]');
        memoNotes.forEach(qnty => {
            if(CoilUsageCopy && CoilUsageCopy.length) {
                CoilUsageCopy.forEach(itemUse => {
                    if(itemUse.Useid === qnty.dataset.id) itemUse.memo = qnty.value;
                })
            }
        })
        let coilUsed = this.template.querySelectorAll('[data-name="used"]');
        coilUsed.forEach(qnty => {
            if(CoilUsageCopy && CoilUsageCopy.length) {
                CoilUsageCopy.forEach(itemUse => {
                    if(itemUse.Useid === qnty.dataset.id) itemUse.used = qnty.checked;
                })
            }
        })
        let coilGone = this.template.querySelectorAll('[data-name="gone"]');
        coilGone.forEach(qnty => {

            if(CoilUsageCopy && CoilUsageCopy.length) {
                CoilUsageCopy.forEach(itemUse => {
                    if(itemUse.Useid === qnty.dataset.id) itemUse.gone = qnty.checked;
                })
            }
        })

        let coilConfirmID = this.template.querySelectorAll('[data-name="goneCoilId"]');
        coilConfirmID.forEach(qnty => {

            if(CoilUsageCopy && CoilUsageCopy.length) {
                CoilUsageCopy.forEach(itemUse => {
                    if(itemUse.Useid === qnty.dataset.id) itemUse.coilIDConfirm = qnty.value;
                })
            }
        })

        return CoilUsageCopy;
    }
    //olis
    getRelatedOrderLineItems() {
        getRelatedOrderLineItems({woId: this.recordId})
        .then(result => {
            if(result) {
                let lineItemsArray = result;
                this.lineItemsArray = lineItemsArray;
            }
        })
        .catch(error => {
            console.error(error);
        })
    }

    //coils
    getRelatedUsageItems() {
        console.log('getRelatedUsageItems');
        console.log(this.recordId);
        console.log(this.twoStepProcess)
        console.log(this.onStepTwo);
        console.log('this.CoilUsageArray');
        console.log(this.CoilUsageArray);
        getRelatedUsageItems({woId: this.recordId})
        .then(result => {
            if(result) {
                let CoilUsageArray = result;
                this.CoilUsageArray = CoilUsageArray;
                console.log('this.CoilUsageArray- after getRelatedUsageItems [controller]');
                console.log(this.CoilUsageArray);
                console.log('result');
                console.log(result);
                if(this.twoStepProcess && this.onStepTwo && this.CoilUsageArray.length > 0) {

                    for (let i = 0; i < this.CoilUsageArray.length; i++) {
                        if (this.CoilUsageArray[i].used) {
                            this.CoilUsageArray[i].position = i;
                        }
                    }
                    this.currentCoil = this.CoilUsageArray[0];
                }
            }
        })
        .catch(error => {
            console.error(error);
        })
    }

    getWoInformation(){
        console.log('getWoInformation');
        console.log(this.recordId);
        getWOInfo({woId: this.recordId})
        .then(result => {
            console.log('getWoInformation suscessfully');
            console.log(result);
                if(result) {
                    let woInfo = result;
                    console.log(woInfo);
                    this.woInformation = woInfo;
                    this.packInstructions = woInfo.instructions;
                    this.TrimWO = woInfo.isTrim;
                    this.employeeList = woInfo.employeeList;
                    this.twoStepProcess = woInfo.isTwoStep;
                    this.onStepTwo = woInfo.onStepTwo;
                    console.log(this.packInstructions);
                    /*if(this.packInstructions == '' || this.packInstructions == undefined) {
                        this.step1 = false;
                        if(this.woInformation.isNonManufactured == true || this.woInformation.isOutsourced == true) {
                            this.currentCoil = {coilName:'none'};
                            this.currentCoil.olis=[];
                            console.log(this.currentCoil);
                            this.step2 = false;
                            this.step3 = true;
                        }
                        else if (this.CoilUsageArray.length > 0) {
                            this.step2 = true;
                        } else {
                            this.showToast('', 'All coils are completely used');
                            this.step2 = false;
                            this.step5 = true;
                        }
                    }*/
                }
            })
            .catch(error => {
                console.error(error);
        })

    }

    getLocationValues() {
        getPicklistValues({ objectName : 'WorkOrder__c', fieldName : 'Finished_Material_Location__c' })
                .then(result => {
                    if(result) {
                        this.locationValues = result;
                    }
                })
                .catch(error => {
                    console.error(error);
                })
    }

    setCoilId() {
        if(sessionStorage.getItem('coil')) {
            this.coilUsageId = sessionStorage.getItem('coil');
        }
    }

    get validData() {
        let isValid = true;
        let inputFields = this.template.querySelectorAll('[data-type="validate"]');
        inputFields.forEach(inputField => {
            if(!inputField.checkValidity()) {
                inputField.reportValidity();
                isValid = false;
            }
        });
        return isValid;
    }
    rand(){
        return Math.random().toString(36).substr(3);
    }




    async openfileUpload(event) {
        console.log('openfileUpload -from master');
        this.fileUploading = true;
        this.disableCancel = true;
        this.fileData = await Promise.all(
            [...event.target.files].map(file => this.readFile(file))
        );

        this.finishfileUpload();
    }

    readFile(fileSource) {
        return new Promise((resolve, reject) => {
            const fileReader = new FileReader();
            const filename = fileSource.name;
            fileReader.onerror = () => reject(fileReader.error);
            fileReader.onload = () => resolve({ filename, base64: fileReader.result.split(',')[1]});
            fileReader.readAsDataURL(fileSource);
        });
    }


    finishfileUpload() {
        console.log('finishfileUpload -from master');
        console.log(this.trackingToken);
        let count=0;
        if (this.fileData && this.fileData.length) {

            console.log('before uploadFile-apex- from master')
            for (let i = 0; i < this.fileData.length; i++) {
                uploadFile({file: this.fileData[i], recordId: this.bundleId, trackingToken: this.trackingToken}).then(result => {
                    console.log(' files updloaded');
                    count++;
                    console.log('count');
                    console.log(count);
                    if(count == this.fileData.length){
                        console.log('count == this.fileData.length');
                        this.fileUploading = false;
                        this.disableFinish = false;
                    }

                }).catch(error => {
                    this.working = false;
                    console.log('exception');
                    console.log(error);
                    this.showToastError('Get Help', error);
                });

            }
        }

        console.log('count:'+ count);
        console.log('len:' + this.fileData.length);

    }



}