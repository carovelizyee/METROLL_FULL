import { LightningElement, api, track } from 'lwc';
import uploadFile from '@salesforce/apex/UploadQCFormModalController.uploadFile';

export default class UploadQCFormModal extends LightningElement {

    @api recordId; // WorkOrder__c Id
    _submit;
    @api trackingToken;
    @api set submit(value) {
        this._submit = value;
    }
    get submit() {
        return this._submit;
    }
    @track fileData;
    @track filenames;
    isModalOpen = true;
    showSuccessMessage = false;

    async openfileUpload(event) {
        console.log('openfileUpload');

        const file = event.target.files[0];
        if (file) {
            this.fileData = await this.readFile(file);
            console.log('this.fileData--', this.fileData);
            this.finishfileUpload();
        }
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



    finishfileUpload(){
        console.log('finishfileUpload--');
        console.log('this.fileData--', this.fileData);
        if(this.fileData) {
            console.log('this.fileData--', this.fileData);
            console.log('this.recordId--', this.recordId);
            uploadFile({ file: this.fileData, recordId: this.recordId }).then( result=>{
                this.showSuccessMessage = true;
            });
        }
        
    }

    /*onfileuploaded() {
        this.dispatchEvent(new CustomEvent('fileUploaded'));
    }*/

    closeModal() {
        this.isModalOpen = false;
    }

}