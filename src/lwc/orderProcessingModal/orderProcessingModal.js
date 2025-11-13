import { LightningElement,track, api} from 'lwc';

export default class OrderProcessingModal extends LightningElement {

    @track validation = {scanCoils: false, machineSettings: false, instructions: false}
    @api validationData;

    get instructionValue() {
        return this.validationData.is2PartWorkOrder && !this.validationData.isPart1 ? this.validationData.instructionPart2 : this.validationData.instruction;
    }

    get machineSettingsValue() {
        return this.validationData.is2PartWorkOrder && !this.validationData.isPart1 ? this.validationData.machineSettingsPart2 : this.validationData.machineSettings;
    }


    handleValidationButtonClick(event) {
        console.log('handleValidationButtonClick');
        console.log(this.validationData);
        if(event.target.dataset.name === 'instruction') {
            this.dispatchEvent(
                new CustomEvent("instruction", {
                    detail: {},
                    bubbles: true,
                    composed: true
                })
            );
        } 
        if(event.target.dataset.name === 'machine') {
            this.dispatchEvent(
                new CustomEvent("machine", {
                    detail: {},
                    bubbles: true,
                    composed: true
                })
            );
        }
        if(event.target.dataset.name === 'qr') {
            this.dispatchEvent(
                new CustomEvent("qr", {
                    detail: {},
                    bubbles: true,
                    composed: true
                })
            );
        }
        
    }

    handleValidation(event) {
        this.dispatchEvent(
            new CustomEvent("validate", {
                detail: {
                    scheduleId: event.target.dataset.id
                },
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

    get validData() {
        return this.validationData.qr && this.machineSettingsValue && this.instructionValue;
    }
}