;;;;;;;;;;;;;;;;;;;
;;; Delta messenger

(in-package :delta-messenger)

(setf *delta-handlers* nil)
(add-delta-logger)
(add-delta-messenger "http://deltanotifier/")

;;;;;;;;;;;;;;;;;
;;; Configuration

(in-package :client)
(setf *log-sparql-query-roundtrip* t)
(setf *backend* "http://virtuoso:8890/sparql")

(in-package :server)
(setf *log-incoming-requests-p* t)

;;;;;;;;;;;;;;;;
;;; Prefix types

(in-package :type-cache)
(add-type-for-prefix "http://mu.semte.ch/sessions/" "http://mu.semte.ch/vocabularies/session/Session")

;;;;;;;;;;;;;;;;;
;;; Access rights

(in-package :acl)

;;;;;;;;;;;;;;;;
;;; Prefixes

(define-prefixes
  :mu "http://mu.semte.ch/vocabularies/core/"
  :session "http://mu.semte.ch/vocabularies/session/"
  :ext "http://mu.semte.ch/vocabularies/ext/"
  :besluit "http://data.vlaanderen.be/ns/besluit#"
  :organisatie "http://lblod.data.gift/vocabularies/organisatie/"
  :schema "http://schema.org/"
  :cogs "http://vocab.deri.ie/cogs#"
  :nfo "http://www.semanticdesktop.org/ontologies/2007/03/22/nfo#"
  :skos "http://www.w3.org/2004/02/skos/core#"
  :org "http://www.w3.org/ns/org#"
  :foaf "http://xmlns.com/foaf/0.1/"
  :bbo "https://www.irit.fr/recherches/MELODI/ontologies/BBO#"
  :bboextension "https://www.teamingai-project.eg/BBOExtension#"
  :reporting "http://lblod.data.gift/vocabularies/reporting/"
  :ipdc "https://productencatalogus.data.vlaanderen.be/ns/ipdc-lpdc#"
  :dpv "https://w3id.org/dpv#"
  :oph "http://lblod.data.gift/vocabularies/openproceshuis/"
  :icr "http://lblod.data.gift/vocabularies/informationclassification/"
  :prov "http://www.w3.org/ns/prov#"
  :os "http://open-services.net/ns/core#"
  :sh "http://www.w3.org/ns/shacl#")

;;;;;;;;;;;;;
;;; User roles

(supply-allowed-group "public")

(supply-allowed-group "authenticated"
  :query "PREFIX session: <http://mu.semte.ch/vocabularies/session/>
          SELECT DISTINCT ?account WHERE {
            <SESSION_ID> session:account ?account.
          }")

(supply-allowed-group "shared-processes-reader"
  :query "PREFIX ext: <http://mu.semte.ch/vocabularies/ext/>
          PREFIX mu: <http://mu.semte.ch/vocabularies/core/>
          SELECT DISTINCT ?session_group WHERE {
            <SESSION_ID> ext:sessionGroup / mu:uuid ?session_group;
                         ext:sessionRole ?role.
            FILTER(?role IN (\"Medewerker-fixed\", \"OpenProcesHuis-Lezer\"))
          }")

(supply-allowed-group "organization-processes-editor"
  :parameters ("graph_extension")
  :query "PREFIX ext: <http://mu.semte.ch/vocabularies/ext/>
          PREFIX mu: <http://mu.semte.ch/vocabularies/core/>
          PREFIX dct: <http://purl.org/dc/terms/>
          SELECT DISTINCT ?graph_extension WHERE {
            {
              <SESSION_ID> ext:sessionGroup ?group ;
                          ext:sessionRole ?role .
              ?group mu:uuid ?group_id ;
                     dct:identifier ?identifier .
            } UNION {
              <SESSION_ID> ext:originalSessionGroup ?group ;
                          ext:originalSessionRole ?role .
              ?group mu:uuid ?group_id ;
                     dct:identifier ?identifier .
            }
            FILTER(?role = \"OpenProcesHuis-Procesbeheerder\")
            BIND(IF(?identifier IN (\"OVO001835\", \"OVO002949\"),
                    \"agentschap-binnenlands-bestuur-digitaal-vlaanderen\",
                    ?group_id) AS ?graph_extension)
          }")

(supply-allowed-group "shared-processes-editor"
  :query "PREFIX ext: <http://mu.semte.ch/vocabularies/ext/>
          PREFIX mu: <http://mu.semte.ch/vocabularies/core/>
          SELECT DISTINCT ?session_group WHERE {
            {
              <SESSION_ID> ext:sessionGroup / mu:uuid ?session_group;
                           ext:sessionRole ?role.
            } UNION {
              <SESSION_ID> ext:originalSessionGroup / mu:uuid ?session_group;
                           ext:originalSessionRole ?role.
            }
            FILTER(?role = \"OpenProcesHuis-Procesbeheerder\")
          }")

(supply-allowed-group "admin"
  :query "PREFIX ext: <http://mu.semte.ch/vocabularies/ext/>
          SELECT DISTINCT ?session_role WHERE {
            VALUES ?session_role {
              \"LoketLB-admin\"
            }
            {
              <SESSION_ID> ext:sessionRole ?session_role.
            } UNION {
              <SESSION_ID> ext:originalSessionRole ?session_role.
            }
          }
          LIMIT 1")

(supply-allowed-group "user-preferences"
  :parameters ("graph_extension")
  :query "PREFIX session: <http://mu.semte.ch/vocabularies/session/>
          PREFIX ext: <http://mu.semte.ch/vocabularies/ext/>
          PREFIX mu: <http://mu.semte.ch/vocabularies/core/>
          PREFIX foaf: <http://xmlns.com/foaf/0.1/>
          SELECT DISTINCT ?graph_extension WHERE {
            <SESSION_ID> session:account ?account ;
                         ext:sessionGroup ?group .
            ?group mu:uuid ?group_id .
            ?person foaf:account ?account ;
                    mu:uuid ?person_id .
            BIND(CONCAT(?group_id, ?person_id) AS ?graph_extension)
          }")

(supply-allowed-group "user-preferences-writer"
  :parameters ("graph_extension")
  :query "PREFIX session: <http://mu.semte.ch/vocabularies/session/>
          PREFIX ext: <http://mu.semte.ch/vocabularies/ext/>
          PREFIX mu: <http://mu.semte.ch/vocabularies/core/>
          PREFIX foaf: <http://xmlns.com/foaf/0.1/>
          SELECT DISTINCT ?graph_extension WHERE {
            <SESSION_ID> session:account ?account ;
                         ext:sessionGroup ?group .
            ?group mu:uuid ?group_id .
            ?person foaf:account ?account ;
                    mu:uuid ?person_id .
            FILTER NOT EXISTS { <SESSION_ID> ext:originalSessionGroup ?original_group }
            BIND(CONCAT(?group_id, ?person_id) AS ?graph_extension)
          }")

(grant (read)
       :to-graph public
       :for-allowed-group "public")

(grant (read)
       :to-graph shared
       :for-allowed-group "shared-processes-reader")

(grant (read)
       :to-graph job
       :for-allowed-group "public")

(grant (read write)
       :to-graph statistics
       :for-allowed-group "public")

(grant (read write)
       :to-graph organizations
       :for-allowed-group "organization-processes-editor")

(grant (read write)
       :to-graph organization-process-steps
       :for-allowed-group "organization-processes-editor")

(grant (read write)
       :to-graph shared
       :for-allowed-group "shared-processes-editor")

(grant (read write)
       :to-graph sessions
       :for-allowed-group "admin")

(grant (read)
       :to-graph reports
       :for-allowed-group "admin")

(grant (read write)
       :to-graph inventory
       :for-allowed-group "admin")

(grant (read)
       :to-graph inventory
       :for-allowed-group "public")

(grant (read)
       :to-graph error
       :for-allowed-group "admin")

(grant (read)
       :to-graph field-configuration
       :for-allowed-group "public")

(grant (read)
       :to-graph user-preferences
       :for-allowed-group "user-preferences")

(grant (read write)
       :to-graph user-preferences
       :for-allowed-group "user-preferences-writer")

(with-scope "http://services.semantic.works/sparql-endpoint-proxy"
  (grant (read)
         :to shared
         :for "authenticated")
  (grant (read)
         :to public
         :for "public")
  (grant (read)
         :to inventory
         :for "public"))

;;;;;;;;;
;;; Graphs

(define-graph shared ("http://mu.semte.ch/graphs/shared")
  ("dpv:Process" x> "ext:hasStatistics")
  ("ext:VersionedProcess" x> "ext:hasStatistics")
  ("schema:ItemList" -> _)
  ("schema:ListItem" -> _)
  ("nfo:FileDataObject" -> _)
  ("ipdc:InstancePublicService" -> _)
  ("ipdc:ConceptualPublicService" -> _)
  ("skos:Concept" -> _)
  ("nfo:Bookmark" -> _)
  ("icr:InformationAsset" -> _)
  ("ext:VersionedInformationAsset" -> _))


(define-graph organizations ("http://mu.semte.ch/graphs/organizations/")
  ("dpv:Process" x> "ext:hasStatistics")
  ("ext:VersionedProcess" x> "ext:hasStatistics")
  ("schema:ItemList" -> _)
  ("schema:ListItem" -> _)
  ("nfo:FileDataObject" -> _)
  ("ipdc:InstancePublicService" -> _)
  ("ipdc:ConceptualPublicService" -> _)
  ("skos:Concept" -> _)
  ("nfo:Bookmark" -> _)
  ("icr:InformationAsset" -> _)
  ("ext:VersionedInformationAsset" -> _))

(define-graph organization-process-steps ("http://mu.semte.ch/graphs/process-steps/organizations/")
  ("skos:Concept" -> _) ;; should only be concepts linked to a bpmn element but thats not possible
  ("bbo:Process" -> _)
  ("bbo:Task" -> _)
  ("bbo:BoundaryEvent" -> _)
  ("bbo:BusinessRuleTask" -> _)
  ("bbo:EndEvent" -> _)
  ("bbo:ErrorEventDefinition" -> _)
  ("bbo:Error" -> _)
  ("bbo:ExclusiveGateway" -> _)
  ("bbo:InclusiveGateway" -> _)
  ("bbo:IntermediateThrowEvent" -> _)
  ("bbo:ManualTask" -> _)
  ("bbo:MessageEventDefinition" -> _)
  ("bbo:ParallelGateway" -> _)
  ("bbo:Property" -> _)
  ("bbo:ReceiveTask" -> _)
  ("bbo:ScriptTask" -> _)
  ("bbo:SendTask" -> _)
  ("bbo:SequenceFlow" -> _)
  ("bbo:ServiceTask" -> _)
  ("bbo:StartEvent" -> _)
  ("bbo:SubProcess" -> _)
  ("bbo:UserTask" -> _)
  ;; BBO extensions
  ("bboextension:Association" -> _)
  ("bboextension:Collaboration" -> _)
  ("bboextension:DataInputAssociation" -> _)
  ("bboextension:DataObject" -> _)
  ("bboextension:DataObjectReference" -> _)
  ("bboextension:DataOutputAssociation" -> _)
  ("bboextension:DataStoreReference" -> _)
  ("bboextension:Lane" -> _)
  ("bboextension:LaneSet" -> _)
  ("bboextension:MessageFlow" -> _)
  ("bboextension:Participant" -> _)
  ("bboextension:TextAnnotation" -> _)
  ;; Without resource definitions
  ("bbo:Activity" -> _)
  ("bbo:CallableElement" -> _)
  ("bbo:CatchEvent" -> _)
  ("bbo:Event" -> _)
  ("bbo:EventDefinition" -> _)
  ("bbo:FlowElement" -> _)
  ("bbo:FlowElementsContainer" -> _)
  ("bbo:FlowNode" -> _)
  ("bbo:Gateway" -> _)
  ("bbo:RootElement" -> _)
  ("bbo:ThrowEvent" -> _))

(define-graph public ("http://mu.semte.ch/graphs/public")
  ("besluit:Bestuurseenheid" -> _)
  ("foaf:Person" -> _)
  ("foaf:OnlineAccount" -> _)
  ("skos:Concept" -> _)
  ("org:Organization" -> _)
  ("org:Site" -> _)
  ("schema:ContactPoint" -> _)
  ("organisatie:TypeVestiging" -> _)
  ("organisatie:BestuurseenheidClassificatieCode" -> _)
  ("organisatie:OrganisatieStatusCode" -> _)
  ("skos:ConceptScheme" -> _))

(define-graph inventory ("http://mu.semte.ch/graphs/inventory")
  ("oph:ConceptueelProces" -> _)
  ("skos:Concept" -> _))

(define-graph job ("http://mu.semte.ch/graphs/bpmn-job")
  ("cogs:Job" -> _))

(define-graph sessions ("http://mu.semte.ch/graphs/sessions")
  ("session:Session" -> _))

(define-graph reports ("http://mu.semte.ch/graphs/reports")
  ("reporting:Report" -> _)
  ("nfo:FileDataObject" -> _))

(define-graph statistics ("http://mu.semte.ch/graphs/statistics")
  ("ext:ProcessStatistic" -> _)
  ("dpv:Process" -> "ext:hasStatistics"))

(define-graph error ("http://mu.semte.ch/graphs/errors")
  ("os:Error" -> _)
  ("oph:Error" -> _))

(define-graph field-configuration ("http://mu.semte.ch/graphs/field-configuration")
  ("oph:Field" -> _)
  ("oph:TableColumn" -> _))

(define-graph user-preferences ("http://mu.semte.ch/graphs/user-preferences/")
  ("oph:TableColumn" -> "sh:order")
  ("oph:TableColumn" -> "oph:isVisible"))