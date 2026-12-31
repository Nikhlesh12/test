# Vercel par website upload karna

Yeh folder static website hai. Isme `index.html`, `assets/`, `favicon.png`, `apple-touch-icon.png`, aur `vercel.json` ko ek saath rakhein.

## Dashboard se upload

1. Vercel.com par login karein.
2. Dashboard mein **Add New → Project** kholein.
3. Agar **Deploy** page par drag-and-drop upload dikh raha ho, poora website folder (ya uski ZIP) upload karein. Upload mein `index.html` root par hona chahiye, kisi extra nested folder ke andar nahi.
4. Framework preset **Other** rakhein. Build command aur output directory khaali chhod dein, kyunki yeh pehle se built static files hain.
5. **Deploy** dabayein. Deploy complete hone par Vercel URL khol kar page check karein.

## Agar dashboard mein folder upload option na aaye

Vercel mein project folder ko locally deploy karne ka seedha tareeqa Vercel CLI hai. Node.js install karke website folder mein terminal kholein, phir chalayein:

```text
npx vercel
```

Prompts mein login karein, naya project link/create karein aur defaults accept karein. Production URL ke liye:

```text
npx vercel --prod
```

## Zaroori baat

`vercel.json` direct links/SPA routes ko `index.html` par bhejta hai. Website ka chat `/api/chat` ko call karta hai, lekin is folder mein us API ka server code nahi hai. Isliye static deploy ke baad website render hogi, magar chat tab tak reply nahi karega jab tak us endpoint ko alag se deploy/configure na kiya jaye.
