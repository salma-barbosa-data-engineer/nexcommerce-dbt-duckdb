{#
  Por padrão o dbt junta o schema do profile com o da camada (main_bronze).
  Aqui cada camada usa o próprio nome: bronze, silver, gold.
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
