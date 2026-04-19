#
# Ella AI Testing Script
#

extends RigidBody2D

var weights_cache: Array[float] = [5.0]
# Called when the node enters the scene tree for the first time.

func weight_noise(values: int, intensity: float) -> Array[float]:
	var noise: Array[float] = []
	for i in range(values):
		noise.append(randf_range(-0.1*intensity,0.1*intensity))
	return noise

var model: Array[Linear] = []
func _ready() -> void:
	weights_cache = weight_noise(4*16, 6.0)
	
	var l1 = Linear.new()
	l1.set_io(4,16)
	l1.set_weights(weights_cache)
	l1.set_weights(weights_cache)
	model.append(l1)
	weights_cache = weight_noise(16*2, 6.0)
	var l2 = Linear.new()
	l2.set_io(16,2)
	l2.set_weights(weights_cache)
	l2.set_weights(weights_cache)
	model.append(l2)
	
	pass # Replace with function body.

#heartbeats per second
var heartbeat = 30/1

#ignore me
var t = 0.0;

#Rewards during this heartbeat
var beat_rewards = 0.0

func diff_array(a: Array[float], b: Array[float]):
	var diff: Array[float]= []
	for x in range(len(a)):
		diff.append(a[x]- b[x])
	return diff

var ld = 0
var ls = 0.0
var on_ground = false
func _physics_process(delta: float) -> void:
	t+=delta
	if t >= delta:
		t = 0.0
		
		var last_outputs: Array[float] = [0.0,0.0,self.linear_velocity.x,position.x - get_node("../goal").position.x]
		
		for test in model:
			if beat_rewards > 0.0:
				var diff = diff_array(test.get_weights(), test.get_old_weights())
				test.edit_weights(diff)
				test.edit_weights(weight_noise(32, 0.05))
			elif beat_rewards < 0.0:
				var diff = diff_array(test.get_old_weights(), test.get_weights())
				test.set_weights(test.get_old_weights())
				test.edit_weights(diff)
				test.edit_weights(weight_noise(32, 1.6))
			else:
				test.edit_weights(weight_noise(32, 0.15))
			#Run model
			
			last_outputs = (test.run(last_outputs) as Array[float])
		
		if self.position.distance_to(Vector2(get_node("../goal").position.x,self.position.y)) < 10:
			self.linear_velocity.x /= 2
			
		if on_ground:
			print(last_outputs[0]*2000)
			self.apply_force(Vector2(last_outputs[0]*2000,0.0))
			#if abs(last_outputs[1]*1000) > 500:
				#self.apply_impulse(Vector2(0.0,-8000))
		else:
			self.apply_force(Vector2(last_outputs[0]*100,0.0))
		
		beat_rewards = 0.0
		
		if self.position.distance_to(Vector2(get_node("../goal").position.x,self.position.y)) > 10 and on_ground:
			if self.position.x > get_node("../goal").position.x:
				if last_outputs[0] < 0.0:
					beat_rewards = 1.0
				else:
					beat_rewards = -1.0
			else:
				if last_outputs[0] > 0.0:
					beat_rewards = 1.0
				else:
					beat_rewards = -1.0
					
			if self.position.distance_to(Vector2(get_node("../goal").position.x,self.position.y)) < ld:
				beat_rewards+=1
			else:
				beat_rewards-=1
				
		elif self.position.distance_to(Vector2(get_node("../goal").position.x,self.position.y)) <8:
			beat_rewards = 0.5
		else:
			pass#print("done")
		
		
		ld = self.position.distance_to(Vector2(get_node("../goal").position.x,self.position.y))
		
		
		if self.linear_velocity.x > 50:
			self.linear_velocity.x = 50
		elif self.linear_velocity.x < -50:
			self.linear_velocity.x = -50
		


func _on_mousearea_area_entered(area: Area2D) -> void:
	on_ground=true
	


func _on_mousearea_area_exited(area: Area2D) -> void:
	print("left ground")
	on_ground=false
	for n in get_node("mousearea").get_overlapping_areas():
		if n.name == "ground":
			on_ground = true
			
	
