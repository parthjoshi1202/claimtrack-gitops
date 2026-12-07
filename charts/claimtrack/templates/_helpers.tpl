{{- define "claimtrack.dbEnv" -}}
- name: DB_HOST
  value: {{ .Values.postgres.name }}
- name: DB_USER
  valueFrom:
    secretKeyRef:
      name: {{ .Values.dbSecretName }}
      key: POSTGRES_USER
- name: DB_PASSWORD
  valueFrom:
    secretKeyRef:
      name: {{ .Values.dbSecretName }}
      key: POSTGRES_PASSWORD
- name: DB_NAME
  valueFrom:
    secretKeyRef:
      name: {{ .Values.dbSecretName }}
      key: POSTGRES_DB
{{- end }}