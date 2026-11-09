// Parse CAD away from the presentation's UI thread.
importScripts('./vendor/occt/occt-import-js.js');
self.onmessage = async ({ data: url }) => {
  try {
    const response = await fetch(url);
    if (!response.ok) throw Error(`Could not load STEP file (${response.status})`);
    const bytes = new Uint8Array(await response.arrayBuffer());
    const occt = await occtimportjs({ locateFile: file => new URL(`./vendor/occt/${file}`, self.location.href).href });
    const result = occt.ReadStepFile(bytes, {
      linearUnit: 'millimeter', linearDeflectionType: 'absolute_value',
      linearDeflection: 0.05, angularDeflection: 0.3,
    });
    if (!result.success || !result.meshes.some(mesh => mesh.index.array.length)) throw Error('STEP conversion produced no drawable geometry');
    self.postMessage({ meshes: result.meshes });
  } catch (error) {
    self.postMessage({ error: error.message });
  }
};
