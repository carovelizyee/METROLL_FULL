import { LightningElement, api, track} from 'lwc';
import uploadFile from '@salesforce/apex/FileUploaderController.uploadFile'
export default class FileUploader extends LightningElement {
    @api recordId;
    _submit;
    @api trackingToken;
    @api set submit(value) {
        this._submit = value;
        /*if(this._submit && this.fileData !== null ) this.handleUploadFile();*/
    }
    get submit() {
        return this._submit;
    }
    @track fileData = [];
    @track filenames = [];

    async openfileUpload(event) {
        console.log('openfileUpload');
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



    finishfileUpload(){
        console.log('finishfileUpload--');
        console.log(this.trackingToken);
        if(this.fileData && this.fileData.length) {
            uploadFile({ files: this.fileData, recordId: this.recordId, trackingToken: this.trackingToken }).then( result=>{
                //this.dispatchEvent(new CustomEvent('filesUploaded'));
            });
        }
        
    }

    onfilesuploaded() {
        this.dispatchEvent(new CustomEvent('filesUploaded'));
    }

}