import { LightningElement,track, api} from 'lwc';
import updateWorkOrderToComplete from '@salesforce/apex/MaintenanceModalController.updateWorkOrderToComplete';
import uploadFile from '@salesforce/apex/FileUploaderController.uploadFile';



export default class MaintenanceModal extends LightningElement {

    @track validation = {orderProcessing: false, scanCoils: false, machineSettings: false, instructions: false}
    @api validationData;
    @api maintenanceURL = '';
    @api scheduleId = '';
    @api scheduleIsMaintenance;
    @api skipButtonDisabled = false;
    showFileUpload = false;
    completeButtonDisabled = true;
    maintenanceWasCompleted = false;
    fileUploading=false;
    disableFinish=true;
    @track fileData = [];

    get maintenanceURL(){
        return this.validationData.maintenanceURL;
    }

    get scheduleId(){
        return this.validationData.scheduleId;
    }

    get skipButtonDisabled(){
        console.log('skipButtonDisabled');
        console.log(this.scheduleIsMaintenance);
        return this.scheduleIsMaintenance;
    }

    get acceptedFormats() {
        return ['.pdf', '.png', '.jpg', '.jpeg'];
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

            for (let i = 0; i < this.fileData.length; i++) {
                uploadFile({file: this.fileData[i], recordId: this.validationData.woId, trackingToken: this.trackingToken}).then(result => {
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
        this.completeButtonDisabled = false;
    }

    /*handleUploadFinished(event) {
        console.log('handleUploadFinished');
        console.log(this.scheduleId);
        this.completeButtonDisabled = false;
    }*/

    handleMaintenanceCompletedChange(event){
        this.maintenanceWasCompleted = event.target.checked;
        if(this.maintenanceWasCompleted){
            this.showFileUpload = true;
        } else {
            this.showFileUpload = false;
        }
        
    }

    handleComplete(event) {
        console.log('handleComplete');

        updateWorkOrderToComplete({ workOrderId : this.validationData.woId })
            .then(result => {
                if(result){
                    console.log('result');
                    console.log(result);
                    this.dispatchEvent(
                        new CustomEvent("closevalidation", {
                            detail: {},
                            bubbles: true,
                            composed: true
                        })
                    );
                }
            })
            .catch(error => {
                console.error(error);
            })


    }

    handleSkip(event) {
        this.dispatchEvent(
            new CustomEvent("closevalidation", {
                detail: {},
                bubbles: true,
                composed: true
            })
        );
    }

    closeModal(event) {
        this.dispatchEvent(
            new CustomEvent("closevalidation", {
                detail: {},
                bubbles: true,
                composed: true
            })
        );
    }
}