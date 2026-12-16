<script setup>
import { computed, ref } from 'vue'

const yaw = ref(-0.4)
const pitch = ref(0.3)
let pointer
const distance = 7 // metres from interaction point to detector front

// Orthographic projection: the same scale for x, y, and z.
function project(x, y, z) {
  z -= 4.25
  const u = x * Math.cos(yaw.value) + z * Math.sin(yaw.value)
  const v = -x * Math.sin(yaw.value) + z * Math.cos(yaw.value)
  return `${380 + 72 * v},${185 - 72 * (y * Math.cos(pitch.value) - u * Math.sin(pitch.value))}`
}

const cones = computed(() => [3.4, 5.5].map((eta, i) => {
  const radius = distance * Math.tan(2 * Math.atan(Math.exp(-eta)))
  const point = angle => project(radius * Math.cos(angle), radius * Math.sin(angle), distance)
  return {
    eta,
    color: i ? '#D4AF37' : '#D4AF37',
    rim: Array.from({ length: 97 }, (_, n) => point(n * Math.PI / 48)).join(' '),
    edges: Array.from({ length: 8 }, (_, n) => `${project(0, 0, 0)} ${point(n * Math.PI / 4)}`),
  }
}))

// Close the volume with two conical surfaces and an annular end face.
const fillFaces = computed(() => {
  const radii = [3.4, 5.5].map(eta => distance * Math.tan(2 * Math.atan(Math.exp(-eta))))
  const point = (radius, angle) => project(radius * Math.cos(angle), radius * Math.sin(angle), distance)
  return Array.from({ length: 96 }, (_, n) => {
    const a = n * Math.PI / 48
    const b = (n + 1) * Math.PI / 48
    const [outer, inner] = radii
    return [
      `${project(0, 0, 0)} ${point(outer, a)} ${point(outer, b)}`,
      `${project(0, 0, 0)} ${point(inner, a)} ${point(inner, b)}`,
      `${point(outer, a)} ${point(outer, b)} ${point(inner, b)} ${point(inner, a)}`,
    ]
  }).flat()
})

const detectorSections = computed(() => [
  { start: distance, depth: 0.2, color: '#16a34a' },
  { start: distance + 0.2, depth: 1.1, color: '#2563eb' },
].map(({ start, depth, color }) => {
  const rectangle = (width, height, z) => [
    [-width / 2, -height / 2, z], [width / 2, -height / 2, z],
    [width / 2, height / 2, z], [-width / 2, height / 2, z],
  ]
  const front = rectangle(0.93, 1.01, start)
  const back = rectangle(0.93, 1.01, start + depth)
  const holeFront = rectangle(0.084, 0.084, start)
  const holeBack = rectangle(0.084, 0.084, start + depth)
  const faces = []
  for (let i = 0; i < 4; i++) {
    const j = (i + 1) % 4
    faces.push(
      [front[i], front[j], holeFront[j], holeFront[i]],
      [back[i], back[j], holeBack[j], holeBack[i]],
      [front[i], front[j], back[j], back[i]],
      [holeFront[i], holeFront[j], holeBack[j], holeBack[i]],
    )
  }
  const outline = points => points.map(([x, y, z]) => project(x, y, z)).join(' ')
  const edges = [front, back, holeFront, holeBack].map(ring => outline([...ring, ring[0]]))
  for (let i = 0; i < 4; i++) {
    edges.push(outline([front[i], back[i]]), outline([holeFront[i], holeBack[i]]))
  }
  return { color, faces: faces.map(outline), edges }
}))

function drag(event) {
  if (!pointer) return
  yaw.value += (event.clientX - pointer[0]) * 0.01
  pitch.value += (event.clientY - pointer[1]) * 0.01
  pointer = [event.clientX, event.clientY]
}
</script>

<template>
  <svg viewBox="0 0 760 370" style="width: 100%; height: 340px; touch-action: none; cursor: grab"
    aria-label="Rotatable beam axis, pseudorapidity cones, and 93 by 101 by 130 cm detector at 7 metres, with a green 20 cm front, blue 110 cm back, and an 84 mm square through-hole"
    @pointerdown="event => { pointer = [event.clientX, event.clientY]; event.currentTarget.setPointerCapture(event.pointerId) }"
    @pointermove="drag" @pointerup="pointer = null" @pointercancel="pointer = null"
    @lostpointercapture="pointer = null" @click.stop @keydown.stop>
    <g fill="#D4AF37" fill-opacity="0.18" stroke="none">
      <polygon v-for="(face, index) in fillFaces" :key="index" :points="face" />
    </g>
    <g v-for="section in detectorSections" :key="section.color">
      <g :fill="section.color" fill-opacity="0.12" stroke="none">
        <polygon v-for="(face, index) in section.faces" :key="index" :points="face" />
      </g>
      <g fill="none" :stroke="section.color" stroke-width="1" stroke-opacity="0.65">
        <polyline v-for="(edge, index) in section.edges" :key="index" :points="edge" />
      </g>
    </g>
    <polyline :points="`${project(0, 0, -0.3)} ${project(0, 0, 8.8)}`" stroke="currentColor" stroke-width="2" />
    <g v-for="cone in cones" :key="cone.eta" :stroke="cone.color" fill="none">
      <polyline :points="cone.rim" stroke-width="2" />
      <polyline v-for="(edge, index) in cone.edges" :key="index" :points="edge" stroke-opacity="0.5" />
    </g>
    <circle :cx="project(0, 0, 0).split(',')[0]" :cy="project(0, 0, 0).split(',')[1]" r="4" fill="currentColor" />
  </svg>
</template>
