import { LightningElement, api} from 'lwc';
import packagingInstructions from '@salesforce/label/c.Packaging_Instructions';

export default class PackagingInstructionsModal extends LightningElement {
    @api instruction;

    label = {
        packagingInstructions
    };

    handleAccept(event) {
        this.dispatchEvent(
            new CustomEvent("accept", {
                detail: {},
                bubbles: true,
                composed: true
            })
        );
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
}