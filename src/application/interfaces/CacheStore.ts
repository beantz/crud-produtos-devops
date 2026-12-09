export interface CacheStore {
  obter(chave: string): Promise<string | null>;
  guardar(chave: string, valor: string, ttlSegundos: number): Promise<null | string>;
  remover(...chaves: string[]): Promise<null | void>;
  incrementar(chave: string): Promise<number>;
}
