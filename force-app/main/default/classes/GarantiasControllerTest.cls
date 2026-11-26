@isTest
private class GarantiasControllerTest {

    @isTest
    static void retornaGarantiaComCasosAbertos() {
        Account conta = new Account(Name = 'Cliente Garantia');
        insert conta;

        Garantia__c gar = new Garantia__c(
            Conta__c = conta.Id,
            Data_de_Inicio__c = Date.today(),
            Prazo_meses__c = 12,
            Status__c = 'Ativa',
            Cobertura__c = 'Completa'
        );
        insert gar;

        insert new Case(
            AccountId = conta.Id,
            Subject = 'Porta desalinhada',
            Type = 'Defeito',
            Garantia__c = gar.Id
        );

        Test.startTest();
        List<GarantiasController.GarantiaInfo> lista = GarantiasController.buscarGarantias(conta.Id);
        Test.stopTest();

        Assert.areEqual(1, lista.size(), 'Deve trazer a garantia da conta');
        Assert.areEqual(1, lista[0].casosAbertos, 'Deve contar o caso aberto');
        Assert.isTrue(lista[0].diasRestantes > 300, 'Garantia de 12 meses ainda longe do fim');
    }

    @isTest
    static void contaSemGarantiaRetornaVazio() {
        Account conta = new Account(Name = 'Cliente Sem Garantia');
        insert conta;
        Assert.areEqual(0, GarantiasController.buscarGarantias(conta.Id).size(), 'Lista vazia');
    }
}