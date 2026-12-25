import Image from "next/image";

/* Temporary static hero banner supplied by the showroom. The artwork stays fixed. */
export function HeroCars() {
  return (
    <div aria-hidden className="pointer-events-none absolute inset-0 -z-10 bg-ink">
      <Image
        src="/hero/glossy-black-honda-civic-trio.png"
        alt=""
        fill
        preload
        sizes="100vw"
        className="object-cover object-[72%_center] sm:object-center"
      />
      <div className="absolute inset-0 bg-[linear-gradient(90deg,color-mix(in_oklab,var(--color-ink)_70%,transparent)_0%,color-mix(in_oklab,var(--color-ink)_24%,transparent)_58%,transparent_85%)]" />
      <div className="absolute inset-x-0 bottom-0 h-32 bg-gradient-to-t from-ink/65 to-transparent" />
    </div>
  );
}
