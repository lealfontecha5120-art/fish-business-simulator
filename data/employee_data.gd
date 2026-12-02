class_name EmployeeData
extends Resource
## Un empleado que se puede contratar para la pescadería. Un .tres por empleado en
## data/employees/, editable desde el Inspector de Godot.

enum Role { ASSISTANT, COURIER, CLEANER }

@export var id := ""
@export var name_key := ""
@export var description_key := ""
@export var role: Role = Role.ASSISTANT
## Sueldo que se paga cada día que abre la pescadería.
@export var wage_per_day := 10.0
## Pago único al contratar (uniforme, capacitación o moto).
@export var hire_cost := 20.0
@export var required_reputation := 3.5
## Velocidad de trabajo (1 = igual que el jugador con las mismas herramientas): el ayudante
## al preparar pescado y el aseador al limpiar.
@export var work_speed := 0.7
## Color del uniforme (modelo provisional).
@export var color := Color(0.3, 0.6, 0.9)
