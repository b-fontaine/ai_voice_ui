package kit

import "slices"

// A2UIVersion est la seule version A2UI émise par les agents (plan 024, C2) : la valeur
// du champ `version` de chaque message. Un test la relie au `protocolVersion` du contrat
// contracts/a2ui/genesis/v2/catalog.json.
const A2UIVersion = "1.0"

// SurfaceMessages renvoie les messages A2UI v1.0 d'une surface. Si id n'est pas dans
// active : createSurface, updateComponents (un seul composant `root` lié à path) et
// updateDataModel (value à path), dans cet ordre (G4). Si la surface est déjà ouverte
// chez le client, son composant `root` est inchangé : seul updateDataModel est émis
// (pdr-0064, D1).
func SurfaceMessages(catalogID string, active []string, id, component, path string, value map[string]any) []map[string]any {
	// updateDataModel.path est un JSON Pointer brut : il ne prend pas le préfixe `@`,
	// réservé aux liaisons des propriétés de composant.
	data := map[string]any{"version": A2UIVersion, "updateDataModel": map[string]any{
		"surfaceId": id, "path": path, "value": value,
	}}
	if slices.Contains(active, id) {
		return []map[string]any{data}
	}
	return append(SurfaceSkeleton(catalogID, active, id, component, path), data)
}

// SurfaceSkeleton renvoie le squelette d'une surface, c'est-à-dire les deux premiers messages
// de SurfaceMessages (createSurface puis updateComponents), ou rien si la surface est déjà
// ouverte chez le client. Il permet d'afficher la surface avant d'avoir ses données (RG-03).
// La propriété `data` du composant `root` est liée au modèle par {"@path": path} (A2UI v1.0).
func SurfaceSkeleton(catalogID string, active []string, id, component, path string) []map[string]any {
	if slices.Contains(active, id) {
		return nil
	}
	return []map[string]any{
		{"version": A2UIVersion, "createSurface": map[string]any{
			"surfaceId": id, "catalogId": catalogID, "sendDataModel": false,
		}},
		{"version": A2UIVersion, "updateComponents": map[string]any{
			"surfaceId": id,
			"components": []any{
				map[string]any{"id": "root", "component": component, "data": map[string]any{"@path": path}},
			},
		}},
	}
}
