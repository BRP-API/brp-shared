# spec-first en outside-in

Waarom het BRP-API-team eerst specificeert en daarna bouwt, en wat "outside-in" in die werkwijze betekent.

## Het besluit in het kort

1. **Eerst de features**: regels en scenario's in Gherkin, per vertical slice.
2. **Dan de OAS** die uit de features volgt: endpoints, request- en response-bodies, foutmeldingen.
3. **Dan parallel bouwen**: de ontwikkelaar van de step definitions en de ontwikkelaar van de API werken
   tegelijk, allebei tegen de features en de OAS. Geen van beiden kijkt naar de code van de ander om te
   weten wat goed is.

```text
            features (gedrag)            ← het "buiten"
                   │
                   ▼
            OAS (contract)
              ┌────┴─────┐
              ▼          ▼
     step definitions   API             ← het "binnen", parallel gebouwd
              └────┬─────┘
                   ▼
     scenario's draaien tegen de API: groen = af
```

## Wat is outside-in?

Outside-in betekent: je begint bij het gedrag dat iemand buiten het systeem waarneemt, en werkt van
daaruit naar binnen. Pas als duidelijk is wát het systeem moet doen, beslis je hoe.

Dan North, die BDD bedacht, noemt het zo:

> "Behaviour-driven development is an "outside-in" methodology. It starts at the outside by identifying
> business outcomes, and then drills down into the feature set …"
> — Dan North, [What's in a Story?](https://dannorth.net/blog/whats-in-a-story/) (2007)

In zijn oorspronkelijke artikel over BDD beschrijft hij hoe het team de acceptatiecriteria als scenario's
ging opschrijven, in de vorm die we nu als Gherkin kennen:

> "Given some initial context (the givens), When an event occurs, Then ensure some outcomes."
> — Dan North, [Introducing BDD](https://dannorth.net/blog/introducing-bdd/) (2006)

en hij stelt de vraag die een outside-in-team steeds opnieuw stelt:

> "What's the next most important thing the system doesn't do?"
> — Dan North, [Introducing BDD](https://dannorth.net/blog/introducing-bdd/)

### Het buiten en het binnen, voor ons

| Laag | Wat het is | Wie het leest |
|---|---|---|
| Features | Gedrag in de taal van de BRP ("de aangifte van adreswijziging wordt gedaan") | RvIG, gemeenten, het team |
| OAS | Het contract: welke request, welke response, welke foutmelding | Afnemers, ontwikkelaars |
| Step definitions | Vertalen een stap naar een API-aanroep en een controle | Ontwikkelaars |
| API-implementatie | .NET, Kotlin/Spring, Axon, database | Ontwikkelaars |

Outside-in loopt van boven naar beneden door deze tabel. De bovenste twee lagen zijn de specificatie, de
onderste twee de implementatie. De implementatie volgt de specificatie, nooit andersom.

### Een falend scenario is informatie

Bij outside-in faalt een scenario eerst. Dat is geen probleem, maar het doel: het laat zien wat nog niet
af is. Cucumber beschrijft het zo:

> "Taking one example at a time, we automate it by connecting it to the system as a test. The test fails
> because we have not implemented the behaviour it describes yet."
> — Cucumber, [Behaviour-Driven Development](https://cucumber.io/docs/bdd/)

Steve Freeman en Nat Pryce werken hetzelfde idee uit in *Growing Object-Oriented Software, Guided by
Tests* (Addison-Wesley, 2010): elke feature begint met een end-to-end acceptatietest. Zolang die faalt, is
de feature niet af; als hij slaagt, is hij klaar. Binnen die buitenste lus doe je gewone TDD met unit
tests (de "dubbele lus"). Zie hoofdstuk 1 en hoofdstuk 4, "First, Test a Walking Skeleton"
([O'Reilly](https://www.oreilly.com/library/view/growing-object-oriented-software/9780321574442/)).

Vergelijking met .NET: dit is hoe je met Reqnroll (voorheen SpecFlow) werkt als je het "goed" doet. Je
schrijft eerst het `.feature`-bestand, ziet de scenario's rood worden, en schrijft dan pas de
controllers. De omgekeerde volgorde, eerst de controller en dan een feature die beschrijft wat hij doet,
is code-first met Gherkin als testsyntax.

## Waarom spec-first

### De specificatie is het contract

Als de step definitions de service volgen, beslist de implementatie wat er getest wordt. Dan test een
scenario alleen dat de service doet wat hij doet. Een fout in de service wordt zo vastgelegd als
verwacht gedrag.

Een voorbeeld uit dit project: de gebeurtenissen-service gaf een `detail` zonder punt aan het eind, en een
409 zonder `code` en `detail`. De vraag is dan niet "hoe passen we de stap aan?", maar
"wat staat er in de OAS?". Staat het er niet in, dan is dat een gat in de specificatie, dat in de OAS
wordt opgelost. Daarna volgt de service.

### De OAS als bron, ook voor de API

De OpenAPI Initiative raadt design-first sterk aan:

> "… the importance of using Design-first cannot be stressed strongly enough."
>
> "Regardless of your design approach (design-first or code-first) always keep a single source of
> truth …"
> — OpenAPI Initiative, [Best Practices](https://learn.openapis.org/best-practices)

Bij ons is de OAS die ene bron. Daarom valideert Spring MVC requests automatisch tegen de OAS, en
geeft de API bij een ongeldig request een 400 die zelf weer aan de OAS voldoet. De OAS wordt dus niet uit
de code gegenereerd (code-first, zoals Swashbuckle in .NET), maar de code wordt ertegen gecontroleerd.

### Parallel werken

Omdat de features en de OAS vastliggen voordat er gebouwd wordt, hoeven de ontwikkelaar van de step
definitions en die van de API niet op elkaar te wachten. Ze werken tegen hetzelfde contract. Komen ze
samen, dan laten de scenario's zien of ze hetzelfde begrepen hebben. Als dat niet zo is, wijst het
contract aan wie er moet bijsturen.

### Levende documentatie

Gojko Adzic noemt een set uitvoerbare specificaties "living documentation": documentatie die net zo
betrouwbaar is als de code, omdat ze bij elke build wordt gecontroleerd. Een van zijn zeven patronen is
"automating validation without changing specifications": de automatisering past zich aan de specificatie
aan, niet andersom.
— Gojko Adzic, [Specification by Example](https://www.manning.com/books/specification-by-example)
(Manning, 2011)

## Waar het gedrag vandaan komt: discovery

Spec-first betekent niet dat één persoon de features alleen opschrijft. BDD kent drie praktijken
([Cucumber](https://cucumber.io/docs/bdd/), naar Seb Rose en Gáspár Nagy, *The BDD Books*):

1. **Discovery**: samen concrete voorbeelden zoeken en vragen boven water halen. Bij ons: event modeling
   en het bespreken van regels per slice.
2. **Formulation**: de voorbeelden opschrijven als scenario's.
3. **Automation**: de scenario's uitvoerbaar maken met step definitions.

Matt Wynne geeft met Example Mapping een handige toets voor discovery:

> "When the outcome (Then) is unclear, you don't have an example, you have a question."
> — Matt Wynne, [Introducing Example Mapping](https://cucumber.io/blog/bdd/example-mapping-introduction/)
> (2015)

Een vraag hoort niet in een scenario, maar wordt eerst beantwoord. Pas dan volgt de OAS.

## Valkuil: outside-in is meer dan testautomatisering

BDD-auteurs waarschuwen dat teams Gherkin soms alleen als testsyntax gebruiken en de samenwerking
overslaan. Liz Keogh vat de volgorde samen als: gesprekken voeren is belangrijker dan ze vastleggen, en
vastleggen is belangrijker dan ze automatiseren
([InfoQ, 2014](https://www.infoq.com/news/2014/04/bdd-conversation-not-tooling)). Outside-in begint dus
niet bij de eerste falende test, maar bij het gesprek over het gedrag.

## Bronnen

| Bron | Auteur | Waarover |
|---|---|---|
| [Introducing BDD](https://dannorth.net/blog/introducing-bdd/) (2006) | Dan North | Oorsprong van BDD, Given/When/Then als acceptatiecriteria |
| [What's in a Story?](https://dannorth.net/blog/whats-in-a-story/) (2007) | Dan North | BDD als outside-in-methode |
| [Behaviour-Driven Development](https://cucumber.io/docs/bdd/) | Cucumber | Discovery, formulation, automation; falende test eerst |
| [Introducing Example Mapping](https://cucumber.io/blog/bdd/example-mapping-introduction/) (2015) | Matt Wynne | Voorbeelden en vragen scheiden vóór het bouwen |
| [Given When Then](https://martinfowler.com/bliki/GivenWhenThen.html) (2013) | Martin Fowler | Scenario's als specificatie van gedrag |
| [Specification by Example](https://www.manning.com/books/specification-by-example) (2011) | Gojko Adzic | Levende documentatie, specificatie leidend voor automatisering |
| [Growing Object-Oriented Software, Guided by Tests](https://www.oreilly.com/library/view/growing-object-oriented-software/9780321574442/) (2010) | Steve Freeman, Nat Pryce | Acceptatietest eerst, dubbele lus, walking skeleton |
| [Best Practices](https://learn.openapis.org/best-practices) | OpenAPI Initiative | Design-first, één bron van waarheid |
| [InfoQ-nieuwsbericht over BDD als gesprek](https://www.infoq.com/news/2014/04/bdd-conversation-not-tooling) (2014) | InfoQ, met Liz Keogh | Gesprek boven automatisering |
