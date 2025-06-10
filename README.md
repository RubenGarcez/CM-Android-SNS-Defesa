[![Review Assignment Due Date](https://classroom.github.com/assets/deadline-readme-button-22041afd0340ce965d47ae6ef1cefeee28c7c493a6346c4f15d667ab976d596c.svg)](https://classroom.github.com/a/0pdlt3gZ)
# Projeto CM Hospitais Parte 2

Tiago Ferreira - A22106316
Ruben Garcez - A22007499

------------------------------------

![img_5.png](img_5.png)
![img_1.png](img_1.png)
![img_2.png](img_2.png)
![img_3.png](img_3.png)
![img_6.png](img_6.png)

------------------------------------

    Funcionalidades:

    -Dashboard: 
        -Obter informação do hospital com melhor média de avaliações.  
        -Obter informação do hospital mais próximo do utilizador.
    
    -Lista:
        -Obter via API a lista de hospitais disponiveis e respetiva informação de cada um
        possibilidade de pesquisar por nome de hospital.

    -Detail page:
        -Listar a informação dos hospitais (Nome, morada, Nº telefone, email, urgência, distancia, avaliações).
    
    -Mapa: 
        -Visualização da localização do utilizador, bem como a localização dos hospitais da API 
        a partir de marcadores, opção de entrar nos detalhes carregando nos marcadores.
    
    -Avaliações:
        -Inserção de avaliações nos hospitais disponibilizados pela API.

    -Modo Offline:
        -Caso o Utilizador esteja offline, a app continua funcional, se os hospitais já tiverem 
        sido carregados, ficam disponiveis para visualização a partir da base de dados local, 
        se não, a app espera que o utlizador tenha connectividade para carregar os mesmos, automaticamente.

------------------------------------

Previsão de nota: 15 Valores

------------------------------------

    Arquitetura da aplicação
    
    -Aplicação inicia 

    -Dashboard -> Obter hospital com melhor avaliação 
               -> Obter hospital mais perto do user
    
    -Lista -> Utilizador online?
              Sim? -> Obter Hospitais da API -> Apresentar lista
              Não? -> Hospitais na base de dados?
                      Sim? -> Carregar lista de hospitais BD
                      Não? -> Esperar estar online
    
    -Detalhe hospital -> 
              Utilizador online?
              Sim? -> Obter detalhe da API -> Apresentar detalhe
              Não? -> Hospitais na base de dados?
                      Sim? -> Carregar detalhe de hospitais BD -> Apresentar detalhe
                      Não? -> Esperar estar online
              Carregar avaliações da base de dados (estando online ou offline)
    
    -Mapa ->
              Utilizador online?
              Sim? -> Obter hospitais da API -> Apresentar marcadores hospitais 
                                             -> Apresentar localização utilizador
              Não? -> Apresentar apenas localização utilizador
              Marcadores redirecionam para detalhe do hospital
    
    -Avaliações -> 
              Utilizador online?
              Sim? -> Obter hospitais da API -> Apresentar caixa seleção hospitais 
                                             -> Apresentar campos de avaliação
              Não? -> Hospitais na base de dados?
                   -> Sim? -> Carregar hospitais da BD -> Apresentar caixa seleção hospitais 
                                                       -> Apresentar campos de avaliação
                   -> Não? -> Esperar estar online (Não é possivel fazer avaliações)

------------------------------------

Link video YouTube
https://www.youtube.com/watch?v=gVh2B9sl7V0

------------------------------------

    Descrição das Classes de Lógica de Negócio

    Classe HttpSnsDataSource:

        -Atributos:
            *Nenhum

        -Métodos:
            *Future<void> attachEvaluation(int hospitalId, EvaluationReport report)
            *Future<List<Hospital>> getAllHospitals()
            *Future<Hospital> getHospitalDetailById(int hospitalId)
            *Future<List<WaitingTime>> getHospitalWaitingTimes(int hospitalId)
            *Future<List<Hospital>> getHospitalsByName(String name)
            *Future<void> insertHospital(Hospital hospital)
            *Future<void> insertWaitingTime(int hospitalId, dynamic waitingTime)

    Classe SqfliteSnsDataSource:

        -Atributos:
            *_database - Database?

        -Métodos:
            *Future<void> init()
            *Future<void> attachEvaluation(int hospitalId, EvaluationReport report)
            *Future<List<EvaluationReport>> getEvaluations(int id)
            *Future<List<Hospital>> getAllHospitals()
            *Future<Hospital> getHospitalDetailById(int hospitalId)
            *Future<List<WaitingTime>> getHospitalWaitingTimes(int hospitalId)
            *Future<List<Hospital>> getHospitalsByName(String name)
            *Future<void> insertHospital(Hospital hospital)
            *Future<void> deleteAll()
            *Future<void> insertWaitingTime(int hospitalId, dynamic waitingTime)

    Classe SnsRepository:

        -Atributos:
            *httpclient - HttpSnsDataSource
            *dataBase - SqfliteSnsDataSource
            *connectivity - ConnectivityModule
            *location - LocationModule

        -Métodos:
            *Future<void> insertHospital(Hospital hospital)
            *Future<Hospital> getHighestRatedHospital()
            *Future<double> getMedia(int id)
            *Future<Hospital> getClosestHospital()
            *Future<void> attachEvaluation(int hospitalId, EvaluationReport report)
            *Future<Hospital> getHospitalDetailById(int hospitalId)
            *Future<List<WaitingTime>> getHospitalWaitingTimes(int hospitalId)
            *Future<List<Hospital>> getHospitalsByName(String name)
            *Future<List<EvaluationReport>> getEvaluations(int id)
            *Future<List<Hospital>> getAllHospitals()
            *Future<void> insertWaitingTime(int hospitalId, dynamic waitingTime)


    Classe SnsDataSource (abstract):

        -Atributos:
            *Nenhum

        -Métodos:
            *Future<void> insertHospital(Hospital hospital)
            *Future<List<Hospital>> getAllHospitals()
            *Future<List<Hospital>> getHospitalsByName(String name)
            *Future<Hospital> getHospitalDetailById(int hospitalId)
            *Future<void> attachEvaluation(int hospitalId, EvaluationReport report)
            *Future<List<WaitingTime>> getHospitalWaitingTimes(int hospitalId)
            *Future<void> insertWaitingTime(int hospitalId, dynamic waitingTime)

    Classe Hospital:

        -Atributos:
            *id - int
            *name - String
            *latitude - double
            *longitude - double
            *address - String
            *phoneNumber - int
            *email - String
            *reports - List<EvaluationReport>
            *district - String
            *hasEmergency - bool
            *media - double
            *distancia - double

        -Métodos:
            *factory Hospital.fromJSON(Map<String, dynamic> map)
            *factory Hospital.fromDB(Map<String, dynamic> map)
            *Map<String, dynamic> toDb()
            *Future<String> getDistance(LocationModule locationModule)

    Classe EvaluationReport:

        -Atributos:
            *id - int
            *avaliacao - int
            *dateTime - DateTime
            *notas - String
            *hospitalId - int

        -Métodos:
            *Map<String, dynamic> toDb()
            *factory EvaluationReport.fromDB(Map<String, dynamic> map)

------------------------------------

    -Fontes de informação de funcionalidades não abordadas nas aulas:
        -ChatGPT, YouTube : https://www.youtube.com/watch?v=54eX4wx2je0&t=154s&ab_channel=GoogleMapsPlatform
            -Como construir google maps e colocar marcadores em flutter? 
            -Como utilizar geolocalização em flutter?

------------------------------------
             