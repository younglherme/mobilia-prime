@isTest
private class AmbienteTriggerHandlerTest {

    @TestSetup
    static void criarDados() {
        Account conta = new Account(Name = 'Cliente Teste');
        insert conta;

        // usa a primeira etapa aberta do processo de vendas
        String etapa = [
            SELECT ApiName FROM OpportunityStage
            WHERE IsActive = true AND IsClosed = false
            ORDER BY SortOrder LIMIT 1
        ].ApiName;

        insert new List<Opportunity>{
            new Opportunity(Name = 'Projeto A', AccountId = conta.Id, StageName = etapa, CloseDate = Date.today().addDays(30)),
            new Opportunity(Name = 'Projeto B', AccountId = conta.Id, StageName = etapa, CloseDate = Date.today().addDays(30))
        };
    }

    private static Id idDe(String nome) {
        return [SELECT Id FROM Opportunity WHERE Name = :nome].Id;
    }

    private static Decimal totalDe(String nome) {
        return [SELECT Valor_dos_Ambientes__c FROM Opportunity WHERE Name = :nome].Valor_dos_Ambientes__c;
    }

    private static Ambiente__c novoAmbiente(Id oppId, Decimal valor) {
        return new Ambiente__c(
            Opportunity__c = oppId,
            Tipo_de_Ambiente__c = 'Cozinha',
            Movel_Principal__c = 'Bancada',
            Material__c = 'MDF',
            Area__c = 10,
            Valor__c = valor
        );
    }

    @isTest
    static void somaAoInserir() {
        Id oppA = idDe('Projeto A');
        Test.startTest();
        insert new List<Ambiente__c>{ novoAmbiente(oppA, 10000), novoAmbiente(oppA, 5000) };
        Test.stopTest();
        Assert.areEqual(15000, totalDe('Projeto A'), 'Deve somar os dois ambientes');
    }

    @isTest
    static void recalculaAoAlterarValor() {
        Ambiente__c amb = novoAmbiente(idDe('Projeto A'), 10000);
        insert amb;
        Test.startTest();
        amb.Valor__c = 12000;
        update amb;
        Test.stopTest();
        Assert.areEqual(12000, totalDe('Projeto A'), 'Deve refletir o novo valor');
    }

    @isTest
    static void recalculaAsDuasAoTrocarDeOportunidade() {
        Ambiente__c amb = novoAmbiente(idDe('Projeto A'), 8000);
        insert amb;
        Test.startTest();
        amb.Opportunity__c = idDe('Projeto B');
        update amb;
        Test.stopTest();
        Assert.areEqual(0, totalDe('Projeto A'), 'A oportunidade antiga deve zerar');
        Assert.areEqual(8000, totalDe('Projeto B'), 'A nova oportunidade deve receber o valor');
    }

    @isTest
    static void naoRecalculaQuandoNadaMuda() {
        Ambiente__c amb = novoAmbiente(idDe('Projeto A'), 7000);
        insert amb;
        Test.startTest();
        amb.Area__c = 20;
        update amb;
        Test.stopTest();
        Assert.areEqual(7000, totalDe('Projeto A'), 'Mudar a área não altera a soma');
    }

    @isTest
    static void recalculaAoExcluirERestaurar() {
        Ambiente__c amb = novoAmbiente(idDe('Projeto A'), 6000);
        insert amb;
        Test.startTest();
        delete amb;
        Assert.areEqual(0, totalDe('Projeto A'), 'Excluir deve zerar a soma');
        undelete amb;
        Test.stopTest();
        Assert.areEqual(6000, totalDe('Projeto A'), 'Restaurar deve voltar o valor');
    }

    @isTest
    static void funcionaEmMassa() {
        Id oppA = idDe('Projeto A');
        Id oppB = idDe('Projeto B');
        List<Ambiente__c> lote = new List<Ambiente__c>();
        for (Integer i = 0; i < 200; i++) {
            lote.add(novoAmbiente(Math.mod(i, 2) == 0 ? oppA : oppB, 100));
        }
        Test.startTest();
        insert lote;
        Test.stopTest();
        Assert.areEqual(10000, totalDe('Projeto A'), '100 ambientes de 100 na A');
        Assert.areEqual(10000, totalDe('Projeto B'), '100 ambientes de 100 na B');
    }
}