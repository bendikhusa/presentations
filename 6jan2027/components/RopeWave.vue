<script setup>
import { onMounted, onUnmounted, ref } from 'vue'

const canvas = ref(null)
const width = 600
const height = 129
const left = 8
const right = 578
const restY = 53
const halfPacket = 116
const wavelength = 42
const speed = 185 // Canvas units per second.
const pixelScale = 4
let frameId
let motionPreference

function ropeY(x, center) {
  const distance = x - center
  if (Math.abs(distance) >= halfPacket)
    return restY

  // A cosine envelope tapers the traveling wave into the straight rope.
  const envelope = (1 + Math.cos(Math.PI * distance / halfPacket)) / 2
  return restY - 28 * envelope * Math.sin(2 * Math.PI * distance / wavelength)
}

function draw(context, center) {
  context.clearRect(0, 0, width, height)

  context.beginPath()
  context.moveTo(left, 112)
  context.lineTo(584, 112)
  context.lineWidth = 1
  context.strokeStyle = '#211d17'
  context.stroke()
  context.font = 'italic 14px serif'
  context.fillStyle = '#211d17'
  context.fillText('x', 591, 116)

  context.beginPath()
  context.moveTo(left, ropeY(left, center))
  for (let x = left + 0.5; x <= right; x += 0.5)
    context.lineTo(x, ropeY(x, center))
  context.lineWidth = 5
  context.lineJoin = 'round'
  context.strokeStyle = '#da6700'
  context.stroke()

  for (const [x, color] of [[left, '#238239'], [right, '#c73429']]) {
    context.beginPath()
    context.arc(x, ropeY(x, center), 5, 0, 2 * Math.PI)
    context.fillStyle = color
    context.fill()
  }
}

let updateMotion
onMounted(() => {
  const context = canvas.value.getContext('2d')
  if (!context)
    return

  context.scale(pixelScale, pixelScale)
  motionPreference = window.matchMedia('(prefers-reduced-motion: reduce)')
  updateMotion = () => {
    cancelAnimationFrame(frameId)
    const initialCenter = 170
    draw(context, initialCenter)
    if (motionPreference.matches)
      return

    const start = performance.now()
    const entry = left - halfPacket
    const travel = right + halfPacket - entry
    function animate(now) {
      const distance = (initialCenter - entry + speed * (now - start) / 1000) % travel
      draw(context, entry + distance)
      frameId = requestAnimationFrame(animate)
    }
    frameId = requestAnimationFrame(animate)
  }

  updateMotion()
  motionPreference.addEventListener('change', updateMotion)
})

onUnmounted(() => {
  cancelAnimationFrame(frameId)
  motionPreference?.removeEventListener('change', updateMotion)
})
</script>

<template>
  <canvas
    ref="canvas"
    :width="width * pixelScale"
    :height="height * pixelScale"
    role="img"
    aria-label="A transverse wave traveling along a rope from left to right"
  />
</template>
