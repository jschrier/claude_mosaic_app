(* color in a black and white mask image with the target color *)
colorReplace[{color_RGBColor, mask_Image, fraction_}, tol_ : 0.01] :=  With[
  {image = Thumbnail@ ColorReplace[mask, {White -> color, Black -> LightGray}, tol]},
  {color, image, fraction}]

(* compute the fractional area of each color *)
coverage[image_Image, minColorDistance_ : 0.01] :=
 colorReplace /@ 
  DominantColors[image, Automatic,
   {"Color", "CoverageImage", "Coverage"}, 
   MinColorDistance -> minColorDistance]

(* multiply fractional area by true area and mass estimate *)
estimateMass[
   totalArea_?QuantityQ,
   margin_ : 1.15,
   kiloPerArea_ : Quantity[1.36, "Kilograms / Square Foot"],
   areaPerTile_ : Quantity[11.5^2 , "Centimeters"^2]
   ][{color_, mask_, fraction_}] := Module[
  {mass, area},
  area = SetAccuracy[fraction*totalArea, 3];
  mass = SetAccuracy[area*kiloPerArea, 3];
  {color, mask, margin*area/areaPerTile, margin*mass}]

(* final exposed function; cast Quantity to String for web *)
estimateMass[image_Image, area_?QuantityQ] :=
 TableForm@ 
  Map[{#[[1]], #[[2]], ToString[#[[3]]], ToString[#[[4]]]} &]@
   ReverseSortBy[Last]@ Map[estimateMass[area]]@ coverage[image]

form = FormFunction[
    {"image" -> "Image", "width" -> "Quantity", "height" -> "Quantity"},
    estimateMass[#image, #width*#height] &,
    "HTML"]

CloudDeploy[form, Permissions -> "Public"]