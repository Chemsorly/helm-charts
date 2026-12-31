{{- define "cloud-agent.selector" -}}
app.kubernetes.io/name: {{ .name }}
app.kubernetes.io/instance: {{ .root.Release.Name }}
{{- end }}

{{- define "cloud-agent.labels" -}}
{{ include "cloud-agent.selector" . }}
app.kubernetes.io/part-of: cloud-agent
app.kubernetes.io/managed-by: {{ .root.Release.Service }}
helm.sh/chart: {{ .root.Chart.Name }}-{{ .root.Chart.Version }}
{{- end }}

{{- define "cloud-agent.image" -}}
{{ .root.Values.image.repository }}:{{ .name }}-{{ .root.Values.image.tag }}
{{- end }}

{{- define "cloud-agent.podSecurity" -}}
runAsNonRoot: true
runAsUser: 1654
seccompProfile: { type: RuntimeDefault }
{{- end }}

{{- define "cloud-agent.containerSecurity" -}}
allowPrivilegeEscalation: false
readOnlyRootFilesystem: true
capabilities: { drop: [ALL] }
{{- end }}

{{- define "cloud-agent.apart" -}}
podAntiAffinity:
  preferredDuringSchedulingIgnoredDuringExecution:
    - weight: 100
      podAffinityTerm:
        topologyKey: kubernetes.io/hostname
        labelSelector:
          matchLabels: {{- include "cloud-agent.selector" . | nindent 12 }}
{{- end }}

{{/* The same for the API and the Controller. */}}
{{- define "cloud-agent.limit" -}}
- { name: Limit__CpuRequest, value: {{ .Values.sessions.limit.cpu | quote }} }
- { name: Limit__CpuLimit, value: {{ .Values.sessions.limit.cpu | quote }} }
- { name: Limit__MemoryRequestMi, value: {{ .Values.sessions.limit.memoryMi | quote }} }
- { name: Limit__MemoryLimitMi, value: {{ .Values.sessions.limit.memoryMi | quote }} }
- { name: Limit__DriveGi, value: {{ .Values.sessions.limit.driveGi | quote }} }
- { name: Limit__Root, value: {{ .Values.sessions.root.allowed | quote }} }
{{- end }}
