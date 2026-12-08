System.debug('hello, world');

List<Account> accList = new List<Account>();

for(Integer i = 1; i <= 1000; i++)
{
    Account acc = new Account(Name='Batch Test account ' + i, AnnualRevenue= 100000 + i);
    accList.add(acc);
}

insert accList;

System.debug('Accounts inserted : ' + accList.size());