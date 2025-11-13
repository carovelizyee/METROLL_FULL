import { LightningElement, api, track} from 'lwc';

export default class ScanCoilModal extends LightningElement {

    @track validSchedule = false;

    _validationData;
    @api set validationData(value) {
        this._validationData = value;
    }

    get validationData() {
        return this._validationData;
    }


    get scanButtonsDisabled() {
        let result = false;
        if (this.validationData) {
            // for each validationData.workOrder.coils sum the Total_Linear_Ft_Remaining and compare it to the woQtyRemaining
            let totalLinearFtRemaining = 0;
            this.validationData.workOrder.coils.forEach(coil => {
                totalLinearFtRemaining += Number(coil.Total_Linear_Ft_Remaining);
                
            });
            if(totalLinearFtRemaining < this.validationData.workOrder.coils[0].woQtyRemaining){
                result = true;
            }
        }
        return result;
    }

    closeModal(event) {
        this.dispatchEvent(
            new CustomEvent("closevalidationmodal", {
                detail: {},
                bubbles: true,
                composed: true
            })
        );
    }

    handleScanCoilQr(event) {
        console.log('handleScanCoilQr coilId: ' + event.target.dataset.id);
        this.dispatchEvent(
            new CustomEvent("scan", {
                detail: {
                    coilId: event.target.dataset.id
                },
                bubbles: true,
                composed: true
            })
        );
    }

    handleReplaceCoil(event) {
        console.log('event "replace"');
        console.log('coilId: ' + event.target.dataset.id);
        console.log('validationData.workOrder.coils: ' + JSON.stringify(this.validationData.workOrder.coils));
        this.dispatchEvent(
            new CustomEvent("replace", {
                detail: {
                    coilId: event.target.dataset.id
                },
                bubbles: true,
                composed: true
            })
        );
    }

    handleAddCoil(event){
        console.log('event "add"');
        console.log('woId: ' + this.validationData.woId);
        this.dispatchEvent(
            new CustomEvent("add", {
                detail: {
                    woId: this.validationData.woId
                },
                bubbles: true,
                composed: true
            })
        );
    }

    submitDetails(event) {
        this.dispatchEvent(
            new CustomEvent('qrdone', {
                detail: {},
                bubbles: true,
                composed: true
            })
        );
    }
}