import { LightningElement, api, track} from 'lwc';
import { NavigationMixin } from "lightning/navigation";
import createUnavailability from '@salesforce/apex/CreateUnavailabilityController.createUnavailability';
import getRecordTypeIdByName from '@salesforce/apex/CreateUnavailabilityController.getRecordTypeIdByName';

export default class CreateUnavailabilityForm extends NavigationMixin(LightningElement) {
    @api recordId;
    @api recordType;
    @api recordTypeId;
    @api navigateToRecord;

    @api objectApiName = 'Unavailability__c';
    @api errorMessage;


    @track descriptionReq = false;

    showSpinner = true;

    connectedCallback() {
        getRecordTypeIdByName({
            rtName: this.recordType
        })
        .then(result => {
            this.recordTypeId = result;
        })
        .catch((error) => {
            this.errorMessage = error.body.message;
        });
    } 
    handleClose(event) {
        this.navigateTo(this.recordId);
    }

    validateFields() {
        var isValidVal = true;
        var inputFields = this.template.querySelectorAll('lightning-input-field');

        inputFields.forEach(inputField => {
            if (!inputField.reportValidity()) {
                isValidVal = false;
            }
        });

        return isValidVal;
    }

    getRecordData() {
        let unavailRecord = {};

        unavailRecord.StartTime__c = this.template.querySelector("[data-name=startTime]").value;
        unavailRecord.EndTime__c = this.template.querySelector("[data-name=endTime]").value;
        unavailRecord.Reason__c = this.template.querySelector("[data-name=reason]").value;
        unavailRecord.ReasonDescription__c = this.template.querySelector("[data-name=reasonDescription]").value;

        if (this.recordType == "Operator") {
            unavailRecord.Operator__c = this.recordId;
        } else {
            unavailRecord.Machine__c = this.recordId;
        }

        return unavailRecord;
    }

    handleSave(event) {
        if (this.validateFields()) {
            const unavailRecord = this.getRecordData();
            createUnavailability({
                newUnavailRecord: unavailRecord,
                rtName: this.recordType
            })
            .then(createdRecord => {
                this.navigateTo(createdRecord.Id);
            })
            .catch((error) => {
                this.errorMessage = error.body.message;
            });
        }
    }

    navigateTo(recordId) {
        this.navigateToRecord('/' + recordId);
    }

    handleLoad(event) {
        this.showSpinner = false;
    }


    handleReasonChange(event) {
        if(event.target.value === 'Other') {
            this.descriptionReq = true;
        } else {
            this.descriptionReq = false;
        }
    }
}