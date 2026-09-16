export const api = async (url, options = {}) => {
  const res = await fetch(url, options);
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(data.message || 'Request failed');
  return data;
};
export const money = n => `₹${Number(n || 0).toLocaleString('en-IN')}`;
export const imageSrc = src => src?.startsWith('http') ? src : (src || '/img/products/pink-beaded-heart-keychain.jpg');
