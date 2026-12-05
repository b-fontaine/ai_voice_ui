package openailive

// AllowLoopbackHTTPForTest renvoie o avec l'exception HTTP de bouclage
// activée, pour les faux serveurs httptest en http://127.0.0.1. Compilé
// seulement avec les tests : la production ne peut pas l'activer
// [ma-openai-go-v4-migration].
func AllowLoopbackHTTPForTest(o Options) Options {
	o.allowLoopbackHTTP = true
	return o
}

// Bornes du journal des types sideband inconnus, exposées aux tests.
const (
	MaxUnknownTypes    = maxUnknownTypes
	MaxLoggedTypeBytes = maxLoggedTypeBytes
)
