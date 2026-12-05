defmodule Dispatcher do
  use Matcher
  define_accept_types [
    html: ["text/html", "application/xhtml+html"],
    json: ["application/json", "application/vnd.api+json"],
    upload: ["multipart/form-data"],
    sparql_json: ["application/sparql-results+json"],
    any: [ "*/*" ],
  ]

  define_layers [ :api, :frontend, :not_found ]

  match "/processes/*path",  %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://cache/processes/"
  end

  match "/versioned-processes/*path",  %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://cache/versioned-processes/"
  end

  match "/process-statistics/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://cache/process-statistics/"
  end

  match "/information-assets/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://cache/information-assets/"
  end

  match "/versioned-information-assets/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://cache/versioned-information-assets/"
  end

  match "/administrative-unit-classification-codes", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, [], "http://cache/administrative-unit-classification-codes/"
  end

  match "/links/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://cache/links/"
  end

  match "/fields/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://cache/fields/"
  end

  match "/table-columns/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://resource/table-columns/"
  end

  ###############################################################
  # API
  ###############################################################

  post "/bpmn",  %{ accept: [:any], layer: :api } do
    Proxy.forward conn, [], "http://bpmn/"
  end

  match "/visio/*path",  %{ accept: [:any], layer: :api } do
    Proxy.forward conn, path, "http://visio/"
  end

  post "/anonymization/*path", %{ accept: [:any], layer: :api } do
    Proxy.forward conn, path, "http://anonymization/"
  end

  match "/process-api/*path", %{ accept: [:any], layer: :api } do
    Proxy.forward conn, path, "http://process/"
  end

  ###############################################################
  # inventory
  ###############################################################
  match "/conceptual-processes/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://cache/conceptual-processes/"
  end

  match "/process-groups/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://cache/process-groups/"
  end

  match "/process-domains/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://cache/process-domains/"
  end

  match "/process-categories/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://cache/process-categories/"
  end

  ###############################################################
  # ipdc
  ###############################################################

  match "/ipdc-instances", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, [], "http://cache/ipdc-instances/"
  end

  match "/ipdc-concepts", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, [], "http://cache/ipdc-concepts/"
  end

  get "/ipdc-products", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, [], "http://cache/ipdc-products/"
  end

  ###############################################################
  # files
  ###############################################################

  get "/files/:id/download", %{ accept: [:any], layer: :api } do
    Proxy.forward conn, [], "http://file/files/" <> id <> "/download"
  end

  post "/files/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://file/files/"
  end

  match "/files/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://cache/files/"
  end

  match "/diagram-lists/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://cache/diagram-lists/"
  end

  match "/diagram-list-items/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://cache/diagram-list-items/"
  end

  ###############################################################
  # jobs
  ###############################################################

  match "/jobs/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://resource/jobs/"
  end

  ###############################################################
  # reports
  ###############################################################

  post "/reports", %{ accept: [:json], layer: :api } do
    Proxy.forward(conn, [], "http://report-generation/reports/")
  end

  match "/reports/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://resource/reports/"
  end

  ###############################################################
  # login
  ###############################################################

  match "/sessions/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://login/sessions/"
  end

  match "/accounts", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, [], "http://cache/accounts/"
  end

  match "/accounts/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://accountdetail/accounts/"
  end

  match "/groups/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://cache/groups/"
  end

  match "/sites/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://cache/sites/"
  end

  match "/mock/sessions/*path", %{ accept: [:any], layer: :api } do
    Proxy.forward conn, path, "http://mock-login/sessions/"
  end

  match "/impersonations/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://impersonation/impersonations/"
  end

  ###############################################################
  # search
  ###############################################################
  match "/search/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://search/"
  end

  ###############################################################
  # sparql endpoint
  ###############################################################

  match "/sparql/*path", %{ accept: [:sparql_json], layer: :api } do
    Proxy.forward conn, path, "http://sparql-endpoint-proxy/sparql"
  end

  ###############################################################
  # API
  ###############################################################
  get "/api/docs/*path", %{ accept: [:any], layer: :api } do
    Proxy.forward conn, path, "http://swagger:8080"
  end

  match "/api/vendor/*path", %{ accept: [:any], layer: :api } do
    Proxy.forward conn, path, "http://vendor-api/"
  end

  get "/m2m/*path", %{ accept: [:any], layer: :api} do
    Proxy.forward conn, path, "http://m2m/"
  end

  post "/m2msessions/*path", %{ accept: [:any], layer: :api} do
    Proxy.forward conn, path, "http://m2m/sessions/"
  end

  ###############################################################
  # LDES
  ###############################################################
  match "/streams/ldes/*path", %{ accept: %{any: true}, layer: :api} do
    Proxy.forward conn, path, "http://ldes-serve-feed/"
  end

  ###############################################################
  # ipdc
  ###############################################################

  get "/ipdc/*path", %{ accept: [:json], layer: :api } do
    Proxy.forward conn, path, "http://ipdc-proxy/"
  end

  match "/plausible/*path", %{ accept: [:any], layer: :api } do
    Proxy.forward conn, path, "http://plausible-proxy/"
  end

  ###############################################################
  # frontend
  ###############################################################

  match "/assets/*path", %{ accept: [:any], layer: :api } do
    Proxy.forward conn, path, "http://frontend/assets/"
  end

  match "/@appuniversum/*path", %{ accept: [:any], layer: :api } do
    Proxy.forward conn, path, "http://frontend/@appuniversum/"
  end

  match "/*_path", %{ accept: [:html], layer: :api } do
    Proxy.forward conn, [], "http://frontend/index.html"
  end

  ###############################################################
  # errors
  ###############################################################

  match "/*_path", %{ accept: [:any], layer: :not_found } do
    send_resp( conn, 404, "{\"error\": {\"code\": 404}")
  end
end
