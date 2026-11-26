import { LightningElement, api, wire } from 'lwc';
import { NavigationMixin, CurrentPageReference } from 'lightning/navigation';
import buscarGarantias from '@salesforce/apex/GarantiasController.buscarGarantias';

export default class GarantiasDaConta extends NavigationMixin(LightningElement) {
    @api recordId;
    contaId;
    garantias = [];
    erro;

    @wire(CurrentPageReference)
    receberPagina(pagina) {
        const id = this.recordId || (pagina && pagina.attributes && pagina.attributes.recordId);
        if (id && id !== this.contaId) {
            this.contaId = id;
            this.carregar();
        }
    }

    async carregar() {
        try {
            const data = await buscarGarantias({ contaId: this.contaId });
            this.garantias = data.map((g) => ({
                ...g,
                classeSelo: this.classeDoSelo(g),
                textoDias: this.textoDosDias(g)
            }));
            this.erro = undefined;
        } catch (error) {
            this.erro = error.body ? error.body.message : 'Erro ao carregar as garantias';
            this.garantias = [];
        }
    }

    get temGarantias() {
        return this.garantias.length > 0;
    }

    get titulo() {
        return `Garantias (${this.garantias.length})`;
    }

    classeDoSelo(g) {
        if (g.status === 'Expirada') return 'selo selo-vermelho';
        if (g.diasRestantes !== null && g.diasRestantes <= 30) return 'selo selo-amarelo';
        return 'selo selo-verde';
    }

    textoDosDias(g) {
        if (g.diasRestantes === null || g.diasRestantes === undefined) return 'Sem data de fim';
        if (g.diasRestantes < 0) return `Venceu há ${Math.abs(g.diasRestantes)} dias`;
        return `Vence em ${g.diasRestantes} dias`;
    }

    abrir(event) {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: { recordId: event.currentTarget.dataset.id, actionName: 'view' }
        });
    }
}