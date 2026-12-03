class_name GoalData
extends Resource
## Una misión (con premio en dinero, por partida) o un logro (permanente, para Steam).
## Misiones en data/missions/, logros en data/achievements/.

enum Kind {
	STAT,             ## una estadística acumulada (stat) llega a `target`
	REPUTATION,       ## la reputación llega a `target`
	ZONE,             ## tiene el permiso de la zona `target_id`
	LOCAL_OWNED,      ## es dueño del local `target_id` ("" = de cualquier local)
	LOCAL_COMPLETED,  ## tiene un local renovado/listo (`target_id` o "" = cualquiera)
	HIRED,            ## tiene al menos `target` empleados
	MONEY,            ## tiene `target` dólares
	TOOLS,            ## compró `target` mejoras en la ferretería
	ACT,              ## llegó al acto `target` (2 = compró la finca en Noruega)
}

@export var id := ""
@export var title_key := ""
@export var description_key := ""
## Orden en la lista (menor primero).
@export var order := 0
@export var kind: Kind = Kind.STAT
## Estadística acumulada (ver GameState.LIFETIME_KEYS) para el tipo STAT.
@export var stat := ""
@export var target := 1.0
@export var target_id := ""
## Premio en dinero (solo misiones).
@export var reward := 0.0
## Nombre del logro en Steamworks (solo logros; se conecta en la Fase 9).
@export var steam_api_name := ""
## Acto de la misión (1 = Colombia, 2 = la empresa en Noruega): solo se cumple y se muestra en su acto. Los
## logros cuentan en cualquier acto.
@export var act := 1
