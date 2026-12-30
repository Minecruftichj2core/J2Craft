extends Spatial

const CHUNK_SIZE = 16
var blocks = {}
var block_meshes = {}
var block_defs = {}
var chunks = {}

func _ready():
    block_defs = {
        0: {"name": "air", "solid": false},
        1: {"name": "grass", "color": Color(0.3,0.8,0.3), "solid": true},
        2: {"name": "dirt", "color": Color(0.5,0.3,0.1), "solid": true},
        3: {"name": "stone", "color": Color(0.5,0.5,0.5), "solid": true},
        4: {"name": "wood", "color": Color(0.4,0.25,0.1), "solid": true},
        5: {"name": "sand", "color": Color(0.9,0.85,0.6), "solid": true},
    }

func generate(radius):
    for cx in range(-radius, radius+1):
        for cz in range(-radius, radius+1):
            generate_chunk(cx, cz)

func generate_chunk(cx, cz):
    var key = Vector2(cx, cz)
    if chunks.has(key):
        return
    chunks[key] = true
    for x in range(CHUNK_SIZE):
        for z in range(CHUNK_SIZE):
            var wx = cx * CHUNK_SIZE + x
            var wz = cz * CHUNK_SIZE + z
            var h = int(8 + sin(wx * 0.1) * 3 + cos(wz * 0.1) * 3)
            for y in range(h):
                var id = 3
                if y == h - 1:
                    id = 1
                elif y > h - 4:
                    id = 2
                blocks[Vector3(wx, y, wz)] = id
                _spawn_block_mesh(Vector3(wx, y, wz), id)

func _spawn_block_mesh(pos, id):
    var mesh = MeshInstance.new()
    var cube = CubeMesh.new()
    cube.size = Vector3(1, 1, 1)
    mesh.mesh = cube
    mesh.translation = pos + Vector3(0.5, 0.5, 0.5)
    var mat = SpatialMaterial.new()
    mat.albedo_color = block_defs[id]["color"]
    mat.roughness = 1.0
    mat.metallic = 0.0
    mesh.material_override = mat
    add_child(mesh)
    block_meshes[pos] = mesh

func get_block(pos):
    return blocks.get(pos, 0)

func set_block(pos, id):
    if id == 0:
        if block_meshes.has(pos):
            block_meshes[pos].queue_free()
            block_meshes.erase(pos)
        blocks.erase(pos)
    else:
        blocks[pos] = id
        if block_meshes.has(pos):
            block_meshes[pos].queue_free()
        _spawn_block_mesh(pos, id)

func is_solid(pos):
    return block_defs.get(get_block(pos), {}).get("solid", false)

func raycast(origin, dir, max_dist):
    var step = dir.normalized() * 0.5
    var cur = origin
    var dist = 0.0
    var last_empty = null
    while dist < max_dist:
        cur += step
        dist += 0.5
        var bpos = Vector3(floor(cur.x), floor(cur.y), floor(cur.z))
        if is_solid(bpos):
            return {"block": bpos, "place": last_empty}
        last_empty = bpos
    return null
