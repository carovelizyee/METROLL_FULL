import { LightningElement, api } from 'lwc';

export default class ApproveProductChangeModal extends LightningElement {

    _approveProductChangeData
    @api set approveProductChangeData(value) {
        this._approveProductChangeData = value;
    }

    get approveProductChangeData() {
        return this._approveProductChangeData;
    }

    approvedCheckboxValue = false;
    inputWorkOrderNumberValue;


    get isDoneButtonEnabled() {

        if(!this.approvedCheckboxValue || this.inputWorkOrderNumberValue !== this.approveProductChangeData.workOrderNumber) {
            return false;
        }
        return true;
    }

    handleApprovedCheckboxChange(event) {
        this.approvedCheckboxValue = event.target.checked;
    }

    handleWorkOrderInputChange(event) {
        let workOrderNumber = event.target.value;
        this.inputWorkOrderNumberValue = workOrderNumber.toString();
    }

    handlePaste(event){
        alert("You cannot paste into this field. Please type out the number.");
        event.preventDefault(); 
    }

    closeModal(event) {
        console.log('closeModal');
        this.dispatchEvent(
            new CustomEvent("close", {
                detail: {
                    value: false
                },
                bubbles: true,
                composed: true
            })
        );
    }

    handleDoneButton(event) {

        console.log('doneButton');
        console.log('this.approveProductChangeData');
        console.log(JSON.stringify(this.approveProductChangeData));
        this.dispatchEvent(
            new CustomEvent("done", {
                detail: {
                    scheduleId: this.approveProductChangeData.scheduleId
                },
                bubbles: true,
                composed: true
            })
        );
    }

}