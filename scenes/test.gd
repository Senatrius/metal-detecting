extends Node3D

@onready var terrain: VoxelLodTerrain = $VoxelLodTerrain

var voxel_tool: VoxelTool

func _ready():
	voxel_tool = terrain.get_voxel_tool()

	voxel_tool.channel = VoxelBuffer.CHANNEL_SDF
	voxel_tool.mode = VoxelTool.MODE_REMOVE

func dig(position: Vector3):
	voxel_tool.do_sphere(position, 1.0)
